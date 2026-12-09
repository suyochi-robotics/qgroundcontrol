/****************************************************************************
 *
 * (c) 2026 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

#include "VehicleFoldableArmFactGroup.h"

#include <QtCore/QByteArray>

#include "Vehicle.h"

VehicleFoldableArmFactGroup::VehicleFoldableArmFactGroup(QObject *parent)
    : FactGroup(0, QStringLiteral(":/json/Vehicle/FoldableArmFactGroup.json"), parent)
{
    _addFact(&_flStateFact);
    _addFact(&_frStateFact);
    _addFact(&_rlStateFact);
    _addFact(&_rrStateFact);
    _addFact(&_deployedCountFact);
    _addFact(&_allDeployedFact);
    _addFact(&_dataValidFact);
    _addFact(&_inputStateFact);
    _addFact(&_sequenceFact);

    _statusTimeoutTimer.setSingleShot(true);
    _statusTimeoutTimer.setInterval(StatusTimeoutMsecs);
    connect(&_statusTimeoutTimer, &QTimer::timeout, this, &VehicleFoldableArmFactGroup::_setDataUnavailable);

    _setDataUnavailable();
}

void VehicleFoldableArmFactGroup::handleMessage(Vehicle *vehicle, const mavlink_message_t &message)
{
    Q_UNUSED(vehicle);

    if (message.msgid != MAVLINK_MSG_ID_NAMED_VALUE_INT) {
        return;
    }

    mavlink_named_value_int_t content{};
    mavlink_msg_named_value_int_decode(&message, &content);

    const QByteArray valueName(content.name, sizeof(content.name));

    if (valueName != QByteArrayLiteral("ARM_STATUS")) {
        return;
    }

    const uint32_t packedStatus = static_cast<uint32_t>(content.value);
    const uint8_t deployedMask = packedStatus & 0x0f;
    const uint8_t validMask = (packedStatus >> 4) & 0x0f;
    const uint8_t statusInputState = (packedStatus >> 8) & 0x07;
    const uint16_t statusSequence = (packedStatus >> 16) & 0xffff;
    const bool inputValid = statusInputState == InputStateValid;

    _setArmStates(deployedMask, validMask, inputValid);
    inputState()->setRawValue(statusInputState);
    sequence()->setRawValue(statusSequence);
    _setTelemetryAvailable(true);
    _statusTimeoutTimer.start();
}

void VehicleFoldableArmFactGroup::_setArmStates(uint8_t deployedMask, uint8_t validMask, bool inputValid)
{
    const auto armState = [deployedMask, validMask, inputValid](uint8_t armBit) {
        if (!inputValid || !(validMask & armBit)) {
            return ArmStateUnknown;
        }

        return (deployedMask & armBit) ? ArmStateDeployed : ArmStateFolded;
    };

    const ArmState fl = armState(1U << 0);
    const ArmState fr = armState(1U << 1);
    const ArmState rl = armState(1U << 2);
    const ArmState rr = armState(1U << 3);

    flState()->setRawValue(fl);
    frState()->setRawValue(fr);
    rlState()->setRawValue(rl);
    rrState()->setRawValue(rr);

    const uint8_t deployed =
        (fl == ArmStateDeployed ? 1 : 0) +
        (fr == ArmStateDeployed ? 1 : 0) +
        (rl == ArmStateDeployed ? 1 : 0) +
        (rr == ArmStateDeployed ? 1 : 0);

    const bool allStatesValid = inputValid && validMask == AllArmsMask;
    deployedCount()->setRawValue(deployed);
    allDeployed()->setRawValue(allStatesValid && deployedMask == AllArmsMask);
    dataValid()->setRawValue(allStatesValid);
}

void VehicleFoldableArmFactGroup::_setDataUnavailable()
{
    _setArmStates(0, 0, false);
    inputState()->setRawValue(0);
    sequence()->setRawValue(0);
    _setTelemetryAvailable(false);
}
