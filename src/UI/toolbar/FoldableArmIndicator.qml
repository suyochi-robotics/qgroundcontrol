/****************************************************************************
 *
 * Foldable-arm toolbar safety indicator
 *
 ****************************************************************************/

import QtQuick

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlightDisplay
import QGroundControl.Palette
import QGroundControl.ScreenTools

Item {
    id: control

    width: height
    anchors.top: parent.top
    anchors.bottom: parent.bottom

    readonly property int stateUnknown:  0
    readonly property int stateFolded:   1
    readonly property int stateDeployed: 2

    property var activeVehicle:
        QGroundControl.multiVehicleManager.activeVehicle

    property int flState: activeVehicle
                          ? Number(activeVehicle.foldableArms.flState.rawValue)
                          : stateUnknown

    property int frState: activeVehicle
                          ? Number(activeVehicle.foldableArms.frState.rawValue)
                          : stateUnknown

    property int rlState: activeVehicle
                          ? Number(activeVehicle.foldableArms.rlState.rawValue)
                          : stateUnknown

    property int rrState: activeVehicle
                          ? Number(activeVehicle.foldableArms.rrState.rawValue)
                          : stateUnknown

    property bool dataValid: activeVehicle
                             ? Boolean(activeVehicle.foldableArms.dataValid.rawValue)
                             : false

    // FlyViewToolBarIndicators uses this property to decide visibility.
    property bool showIndicator:
        activeVehicle && activeVehicle.px4Firmware

    QGCPalette {
        id: qgcPal
    }

    Canvas {
        id: armIcon

        anchors.fill: parent
        anchors.margins: 1

        function stateColor(state) {
            if (!control.dataValid || state === control.stateUnknown) {
                return "#8c8c86"
            }

            if (state === control.stateDeployed) {
                return "#4bc526"
            }

            return "#ff3655"
        }

        function endpoint(name, state) {
            // Folded arms are drawn close to the vehicle body.
            if (state === control.stateFolded) {
                switch (name) {
                case "FL":
                    return { x: width * 0.40, y: height * 0.70 }
                case "FR":
                    return { x: width * 0.60, y: height * 0.70 }
                case "RL":
                    return { x: width * 0.40, y: height * 0.30 }
                default:
                    return { x: width * 0.60, y: height * 0.30 }
                }
            }

            // Deployed and unknown arms use the extended position.
            switch (name) {
            case "FL":
                return { x: width * 0.15, y: height * 0.15 }
            case "FR":
                return { x: width * 0.85, y: height * 0.15 }
            case "RL":
                return { x: width * 0.15, y: height * 0.85 }
            default:
                return { x: width * 0.85, y: height * 0.85 }
            }
        }

        function attachment(name) {
            switch (name) {
            case "FL":
                return { x: width * 0.42, y: height * 0.42 }
            case "FR":
                return { x: width * 0.58, y: height * 0.42 }
            case "RL":
                return { x: width * 0.42, y: height * 0.58 }
            default:
                return { x: width * 0.58, y: height * 0.58 }
            }
        }

        function drawArm(ctx, name, state) {
            const start = attachment(name)
            const end = endpoint(name, state)
            const color = stateColor(state)

            ctx.beginPath()
            ctx.strokeStyle = color
            ctx.lineWidth = Math.max(2, width * 0.075)
            ctx.lineCap = "round"

            ctx.setLineDash(
                !control.dataValid || state === control.stateUnknown
                ? [3, 3]
                : []
            )

            ctx.moveTo(start.x, start.y)
            ctx.lineTo(end.x, end.y)
            ctx.stroke()

            ctx.setLineDash([])

            ctx.beginPath()
            ctx.strokeStyle = color
            ctx.fillStyle = qgcPal.toolbarBackground
            ctx.lineWidth = Math.max(1, width * 0.04)
            ctx.arc(
                end.x,
                end.y,
                Math.max(2.5, width * 0.09),
                0,
                Math.PI * 2
            )
            ctx.fill()
            ctx.stroke()
        }

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()

            drawArm(ctx, "FL", control.flState)
            drawArm(ctx, "FR", control.frState)
            drawArm(ctx, "RL", control.rlState)
            drawArm(ctx, "RR", control.rrState)

            // Vehicle body
            ctx.fillStyle = qgcPal.toolbarBackground
            ctx.strokeStyle = control.dataValid
                              ? qgcPal.buttonText
                              : "#8c8c86"
            ctx.lineWidth = 1.5

            ctx.fillRect(
                width * 0.40,
                height * 0.34,
                width * 0.20,
                height * 0.32
            )

            ctx.strokeRect(
                width * 0.40,
                height * 0.34,
                width * 0.20,
                height * 0.32
            )
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    QGCMouseArea {
        anchors.fill: parent
        hoverEnabled: true

        onClicked: {
            mainWindow.showIndicatorDrawer(
                foldableArmIndicatorPage,
                control
            )
        }
    }

    Component {
        id: foldableArmIndicatorPage

        ToolIndicatorPage {
            contentComponent: Component {
                FoldableArmStatusIndicator {
                    flState: control.flState
                    frState: control.frState
                    rlState: control.rlState
                    rrState: control.rrState

                    dataValid: control.dataValid
                    vehicleArmed: control.activeVehicle
                                  ? control.activeVehicle.armed
                                  : false
                }
            }
        }
    }

    onFlStateChanged: armIcon.requestPaint()
    onFrStateChanged: armIcon.requestPaint()
    onRlStateChanged: armIcon.requestPaint()
    onRrStateChanged: armIcon.requestPaint()
    onDataValidChanged: armIcon.requestPaint()
}