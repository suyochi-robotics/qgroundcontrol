/****************************************************************************
 *
 * (c) 2026 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

#pragma once

#include <QtCore/QTimer>

#include "FactGroup.h"

class VehicleFoldableArmFactGroup : public FactGroup
{
    Q_OBJECT
    Q_PROPERTY(Fact *flState        READ flState        CONSTANT)
    Q_PROPERTY(Fact *frState        READ frState        CONSTANT)
    Q_PROPERTY(Fact *rlState        READ rlState        CONSTANT)
    Q_PROPERTY(Fact *rrState        READ rrState        CONSTANT)
    Q_PROPERTY(Fact *deployedCount  READ deployedCount  CONSTANT)
    Q_PROPERTY(Fact *allDeployed    READ allDeployed    CONSTANT)
    Q_PROPERTY(Fact *dataValid      READ dataValid      CONSTANT)
    Q_PROPERTY(Fact *inputState     READ inputState     CONSTANT)
    Q_PROPERTY(Fact *sequence       READ sequence       CONSTANT)

public:
    enum ArmState : uint8_t {
        ArmStateUnknown = 0,
        ArmStateFolded = 1,
        ArmStateDeployed = 2,
    };
    Q_ENUM(ArmState)

    explicit VehicleFoldableArmFactGroup(QObject *parent = nullptr);

    Fact *flState()       { return &_flStateFact; }
    Fact *frState()       { return &_frStateFact; }
    Fact *rlState()       { return &_rlStateFact; }
    Fact *rrState()       { return &_rrStateFact; }
    Fact *deployedCount() { return &_deployedCountFact; }
    Fact *allDeployed()   { return &_allDeployedFact; }
    Fact *dataValid()     { return &_dataValidFact; }
    Fact *inputState()    { return &_inputStateFact; }
    Fact *sequence()      { return &_sequenceFact; }

    void handleMessage(Vehicle *vehicle, const mavlink_message_t &message) final;

private slots:
    void _setDataUnavailable();

private:
    void _setArmStates(uint8_t deployedMask, uint8_t validMask, bool inputValid);

    static constexpr int StatusTimeoutMsecs = 1500;
    static constexpr uint8_t AllArmsMask = 0x0f;
    static constexpr uint8_t InputStateValid = 4;

    Fact _flStateFact       = Fact(0, QStringLiteral("flState"),       FactMetaData::valueTypeUint8);
    Fact _frStateFact       = Fact(0, QStringLiteral("frState"),       FactMetaData::valueTypeUint8);
    Fact _rlStateFact       = Fact(0, QStringLiteral("rlState"),       FactMetaData::valueTypeUint8);
    Fact _rrStateFact       = Fact(0, QStringLiteral("rrState"),       FactMetaData::valueTypeUint8);
    Fact _deployedCountFact = Fact(0, QStringLiteral("deployedCount"), FactMetaData::valueTypeUint8);
    Fact _allDeployedFact   = Fact(0, QStringLiteral("allDeployed"),   FactMetaData::valueTypeBool);
    Fact _dataValidFact     = Fact(0, QStringLiteral("dataValid"),     FactMetaData::valueTypeBool);
    Fact _inputStateFact    = Fact(0, QStringLiteral("inputState"),    FactMetaData::valueTypeUint8);
    Fact _sequenceFact      = Fact(0, QStringLiteral("sequence"),      FactMetaData::valueTypeUint16);

    QTimer _statusTimeoutTimer;
};
