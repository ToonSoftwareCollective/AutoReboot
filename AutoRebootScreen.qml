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

	// layout: fixed columns, everything left aligned
	property int leftMargin: isNxt ? 60 : 45
	property int labelWidth: isNxt ? 330 : 260
	property int rowHeight: isNxt ? 58 : 46
	property int smallButton: isNxt ? 60 : 50
	property int valueWidth: isNxt ? 190 : 150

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
			left: parent.left
			leftMargin: autoRebootScreen.leftMargin
		}
		spacing: isNxt ? 14 : 10

		Text {
			font.family: qfont.bold.name
			font.pixelSize: qfont.titleText
			color: colors.foreground
			text: app.statusStr
		}

		Text {
			font.family: qfont.regular.name
			font.pixelSize: qfont.bodyText
			color: colors.foreground
			text: app.lastStart
		}

		Item { width: 1; height: isNxt ? 16 : 10 }

		// Aan / uit
		Item {
			width: labelWidth + 2 * smallButton + valueWidth + 20
			height: rowHeight
			Text {
				anchors { left: parent.left; verticalCenter: parent.verticalCenter }
				font.family: qfont.regular.name
				font.pixelSize: qfont.titleText
				color: colors.foreground
				text: "Automatisch herstarten"
			}
			StandardButton {
				x: labelWidth
				anchors.verticalCenter: parent.verticalCenter
				width: 2 * smallButton + valueWidth + 20
				text: editEnabled ? "Aan" : "Uit"
				onClicked: editEnabled = !editEnabled
			}
		}

		// Tijd
		Item {
			width: labelWidth + 2 * smallButton + valueWidth + 20
			height: rowHeight
			Text {
				anchors { left: parent.left; verticalCenter: parent.verticalCenter }
				font.family: qfont.regular.name
				font.pixelSize: qfont.titleText
				color: colors.foreground
				text: "Tijd"
			}
			Row {
				x: labelWidth
				anchors.verticalCenter: parent.verticalCenter
				spacing: 10
				StandardButton { width: smallButton; text: "-"; onClicked: { editMinute -= 15; if (editMinute < 0) { editMinute = 45; editHour = (editHour + 23) % 24 } } }
				Text {
					width: valueWidth
					anchors.verticalCenter: parent.verticalCenter
					horizontalAlignment: Text.AlignHCenter
					font.family: qfont.bold.name
					font.pixelSize: qfont.titleText
					color: colors.foreground
					text: pad2(editHour) + ":" + pad2(editMinute)
				}
				StandardButton { width: smallButton; text: "+"; onClicked: { editMinute += 15; if (editMinute > 45) { editMinute = 0; editHour = (editHour + 1) % 24 } } }
			}
		}

		// Frequentie
		Item {
			width: labelWidth + 2 * smallButton + valueWidth + 20
			height: rowHeight
			Text {
				anchors { left: parent.left; verticalCenter: parent.verticalCenter }
				font.family: qfont.regular.name
				font.pixelSize: qfont.titleText
				color: colors.foreground
				text: "Frequentie"
			}
			Row {
				x: labelWidth
				anchors.verticalCenter: parent.verticalCenter
				spacing: 10
				StandardButton { width: smallButton; text: "-"; onClicked: if (editInterval > 1) editInterval-- }
				Text {
					width: valueWidth
					anchors.verticalCenter: parent.verticalCenter
					horizontalAlignment: Text.AlignHCenter
					font.family: qfont.bold.name
					font.pixelSize: qfont.titleText
					color: colors.foreground
					text: intervalText(editInterval)
				}
				StandardButton { width: smallButton; text: "+"; onClicked: if (editInterval < 14) editInterval++ }
			}
		}

		Item { width: 1; height: isNxt ? 16 : 10 }

		Row {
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
