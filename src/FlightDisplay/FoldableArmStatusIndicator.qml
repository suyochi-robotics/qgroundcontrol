/****************************************************************************
 *
 * (c) 2026 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick

import QGroundControl.Controls
import QGroundControl.Palette
import QGroundControl.ScreenTools

Rectangle {
    id: root

    readonly property int stateUnknown:  0
    readonly property int stateFolded:   1
    readonly property int stateDeployed: 2

    property int  flState: stateUnknown
    property int  frState: stateUnknown
    property int  rlState: stateUnknown
    property int  rrState: stateUnknown
    property bool dataValid: false
    property bool vehicleArmed: false

    readonly property int deployedCount:
        (flState === stateDeployed ? 1 : 0) +
        (frState === stateDeployed ? 1 : 0) +
        (rlState === stateDeployed ? 1 : 0) +
        (rrState === stateDeployed ? 1 : 0)

    readonly property bool allDeployed: dataValid && deployedCount === 4

    width:  ScreenTools.defaultFontPixelWidth * 18
    height: ScreenTools.defaultFontPixelHeight * 11.5
    radius: ScreenTools.defaultFontPixelWidth * 0.75
    color: Qt.rgba(qgcPal.window.r, qgcPal.window.g, qgcPal.window.b, 0.94)
    border.width: 1
    border.color: Qt.rgba(qgcPal.text.r, qgcPal.text.g, qgcPal.text.b, 0.25)

    QGCPalette {
        id: qgcPal
    }

    QGCLabel {
        id: titleLabel

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 0.35
        horizontalAlignment: Text.AlignHCenter
        font.bold: true
        font.pointSize: ScreenTools.smallFontPointSize

        text: {
            if (!root.dataValid) {
                return qsTr("No arm data")
            }

            if (root.allDeployed) {
                return qsTr("All arms deployed")
            }

            return qsTr("%1 of 4 arms deployed").arg(root.deployedCount)
        }
    }

    Canvas {
        id: armCanvas

        anchors.top: titleLabel.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: primaryStatusLabel.top
        anchors.leftMargin: ScreenTools.defaultFontPixelWidth * 0.5
        anchors.rightMargin: ScreenTools.defaultFontPixelWidth * 0.5
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 0.1
        anchors.bottomMargin: ScreenTools.defaultFontPixelHeight * 0.1

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()

            const cx = width / 2
            const cy = height / 2
            const bodyHalfWidth = width * 0.09
            const bodyHalfHeight = height * 0.18

            function stateColor(state) {
                if (state === root.stateDeployed) {
                    return "#4bc526"
                }

                if (state === root.stateFolded) {
                    return "#ff3655"
                }

                return "#8c8c86"
            }

            function attachment(name) {
                switch (name) {
                case "FL": return { x: cx - bodyHalfWidth, y: cy - bodyHalfHeight * 0.65 }
                case "FR": return { x: cx + bodyHalfWidth, y: cy - bodyHalfHeight * 0.65 }
                case "RL": return { x: cx - bodyHalfWidth, y: cy + bodyHalfHeight * 0.65 }
                default:   return { x: cx + bodyHalfWidth, y: cy + bodyHalfHeight * 0.65 }
                }
            }

            function deployedEndpoint(name) {
                switch (name) {
                case "FL": return { x: width * 0.20, y: height * 0.20 }
                case "FR": return { x: width * 0.80, y: height * 0.20 }
                case "RL": return { x: width * 0.20, y: height * 0.80 }
                default:   return { x: width * 0.80, y: height * 0.80 }
                }
            }

            function foldedEndpoint(name) {
                switch (name) {
                case "FL": return { x: width * 0.37, y: height * 0.66 }
                case "FR": return { x: width * 0.63, y: height * 0.66 }
                case "RL": return { x: width * 0.37, y: height * 0.34 }
                default:   return { x: width * 0.63, y: height * 0.34 }
                }
            }

            function drawArm(name, state) {
                const start = attachment(name)
                const end = state === root.stateFolded
                        ? foldedEndpoint(name)
                        : deployedEndpoint(name)
                const color = stateColor(state)

                ctx.beginPath()
                ctx.lineWidth = Math.max(3, width * 0.025)
                ctx.lineCap = "round"
                ctx.strokeStyle = color
                ctx.setLineDash(state === root.stateUnknown ? [4, 4] : [])
                ctx.moveTo(start.x, start.y)
                ctx.lineTo(end.x, end.y)
                ctx.stroke()

                ctx.setLineDash([])
                ctx.beginPath()
                ctx.lineWidth = 2
                ctx.strokeStyle = color
                ctx.fillStyle = root.color
                const motorRadius = Math.max(6, width * 0.055)
                ctx.arc(end.x, end.y, motorRadius, 0, Math.PI * 2)
                ctx.fill()
                ctx.stroke()

                ctx.fillStyle = color
                const labelFontSize = Math.max(8, ScreenTools.defaultFontPixelHeight * 0.55)
                ctx.font = labelFontSize + "px sans-serif"
                ctx.textBaseline = "middle"
                ctx.textAlign = "center"

                // Keep the complete label away from the motor circle. Front
                // labels sit above their motors and rear labels below them.
                const isFront = name === "FL" || name === "FR"
                const labelOffset = motorRadius + labelFontSize * 0.7
                ctx.fillText(name + (state === root.stateUnknown ? " ?" : ""),
                             end.x, end.y + (isFront ? -labelOffset : labelOffset))
            }

            drawArm("FL", root.flState)
            drawArm("FR", root.frState)
            drawArm("RL", root.rlState)
            drawArm("RR", root.rrState)

            ctx.setLineDash([])
            ctx.fillStyle = qgcPal.windowShade
            ctx.strokeStyle = qgcPal.text
            ctx.lineWidth = 1
            ctx.fillRect(cx - bodyHalfWidth, cy - bodyHalfHeight,
                         bodyHalfWidth * 2, bodyHalfHeight * 2)
            ctx.strokeRect(cx - bodyHalfWidth, cy - bodyHalfHeight,
                           bodyHalfWidth * 2, bodyHalfHeight * 2)

            ctx.beginPath()
            ctx.fillStyle = qgcPal.text
            ctx.moveTo(cx, cy - bodyHalfHeight - 10)
            ctx.lineTo(cx - 8, cy - bodyHalfHeight)
            ctx.lineTo(cx + 8, cy - bodyHalfHeight)
            ctx.closePath()
            ctx.fill()
        }
    }

    QGCLabel {
        id: primaryStatusLabel

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: secondaryStatusLabel.top
        horizontalAlignment: Text.AlignHCenter
        font.bold: true
        font.pointSize: ScreenTools.smallFontPointSize

        color: {
            if (!root.dataValid) {
                return "#8c8c86"
            }

            return root.allDeployed ? "#4bc526" : "#ff3655"
        }

        text: {
            if (!root.dataValid) {
                return root.vehicleArmed
                        ? qsTr("Arm-data warning")
                        : qsTr("Arming blocked")
            }

            if (root.allDeployed) {
                return root.vehicleArmed
                        ? qsTr("Positions safe")
                        : qsTr("Ready to arm")
            }

            return root.vehicleArmed
                    ? qsTr("Arm-position warning")
                    : qsTr("Arming blocked")
        }
    }

    QGCLabel {
        id: secondaryStatusLabel

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: ScreenTools.defaultFontPixelHeight * 0.3
        horizontalAlignment: Text.AlignHCenter
        font.pointSize: ScreenTools.smallFontPointSize

        text: root.dataValid
              ? qsTr("%1 of 4 deployed").arg(root.deployedCount)
              : qsTr("Data missing/stale")
    }

    onFlStateChanged: armCanvas.requestPaint()
    onFrStateChanged: armCanvas.requestPaint()
    onRlStateChanged: armCanvas.requestPaint()
    onRrStateChanged: armCanvas.requestPaint()
    onDataValidChanged: armCanvas.requestPaint()
}
