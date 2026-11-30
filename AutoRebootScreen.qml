import QtQuick 2.1
import qb.components 1.0

Screen {
	id: autoRebootScreen
	screenTitle: "Auto Reboot"

	// working copy, only applied when "Opslaan" is pressed
	property bool editEnabled: true
	property int editHour: 3
	property int editMinute: 30
	property int editInterval: 2
	property bool confirmRestart: false

	onShown: {
		editEnabled = app.rebootEnabled
		editHour = app.rebootHour
		editMinute = app.rebootMinute
		editInterval = app.rebootIntervalDays
		confirmRestart = false
	}

	function pad2(n) {
		return (n < 10 ? "0" : "") + n
	}

	function intervalText(d) {
		if (d === 1) return "elke dag"
		if (d === 7) return "elke week"
		return "elke " + d + " dagen"
	}

	Column {
		id: content
		anchors {
			top: parent.top
			topMargin: isNxt ? 30 : 20
			horizontalCenter: parent.horizontalCenter
		}
		spacing: isNxt ? 22 : 16

		Text {
			anchors.horizontalCenter: parent.horizontalCenter
			font.family: qfont.bold.name
			font.pixelSize: qfont.titleText
			color: colors.foreground
			text: app.statusStr
		}

		Text {
			anchors.horizontalCenter: parent.horizontalCenter
			font.family: qfont.regular.name
			font.pixelSize: qfont.bodyText
			color: colors.foreground
			text: app.lastStart
		}

		// Aan / uit
		Row {
			anchors.horizontalCenter: parent.horizontalCenter
			spacing: 20
			Text {
				width: isNxt ? 220 : 170
				anchors.verticalCenter: parent.verticalCenter
				font.family: qfont.regular.name
				font.pixelSize: qfont.titleText
				color: colors.foreground
				text: "Automatisch herstarten"
			}
			StandardButton {
				width: isNxt ? 200 : 160
				text: editEnabled ? "Aan" : "Uit"
				onClicked: editEnabled = !editEnabled
			}
		}

		// Tijd
		Row {
			anchors.horizontalCenter: parent.horizontalCenter
			spacing: 10
			Text {
				width: isNxt ? 230 : 180
				anchors.verticalCenter: parent.verticalCenter
				font.family: qfont.regular.name
				font.pixelSize: qfont.titleText
				color: colors.foreground
				text: "Tijd"
			}
			StandardButton { width: 60; text: "-"; onClicked: { editMinute -= 15; if (editMinute < 0) { editMinute = 45; editHour = (editHour + 23) % 24 } } }
			Text {
				width: isNxt ? 100 : 80
				anchors.verticalCenter: parent.verticalCenter
				horizontalAlignment: Text.AlignHCenter
				font.family: qfont.bold.name
				font.pixelSize: qfont.titleText
				color: colors.foreground
				text: pad2(editHour) + ":" + pad2(editMinute)
			}
			StandardButton { width: 60; text: "+"; onClicked: { editMinute += 15; if (editMinute > 45) { editMinute = 0; editHour = (editHour + 1) % 24 } } }
		}

		// Frequentie
		Row {
			anchors.horizontalCenter: parent.horizontalCenter
			spacing: 10
			Text {
				width: isNxt ? 230 : 180
				anchors.verticalCenter: parent.verticalCenter
				font.family: qfont.regular.name
				font.pixelSize: qfont.titleText
				color: colors.foreground
				text: "Frequentie"
			}
			StandardButton { width: 60; text: "-"; onClicked: if (editInterval > 1) editInterval-- }
			Text {
				width: isNxt ? 160 : 130
				anchors.verticalCenter: parent.verticalCenter
				horizontalAlignment: Text.AlignHCenter
				font.family: qfont.bold.name
				font.pixelSize: qfont.titleText
				color: colors.foreground
				text: intervalText(editInterval)
			}
			StandardButton { width: 60; text: "+"; onClicked: if (editInterval < 14) editInterval++ }
		}

		Row {
			anchors.horizontalCenter: parent.horizontalCenter
			spacing: 20
			StandardButton {
				width: isNxt ? 200 : 160
				text: "Opslaan"
				onClicked: {
					app.applySettings(editEnabled, editHour, editMinute, editInterval)
					confirmRestart = false
				}
			}
			// two taps needed, so a stray touch does not reboot the Toon
			StandardButton {
				width: isNxt ? 260 : 200
				text: confirmRestart ? "Bevestig herstart" : "Nu herstarten"
				onClicked: {
					if (confirmRestart) {
						confirmRestart = false
						app.restartToon()
					} else {
						confirmRestart = true
					}
				}
			}
		}
	}
}
