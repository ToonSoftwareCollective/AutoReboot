import QtQuick 2.1
import qb.components 1.0
import qb.base 1.0
import BxtClient 1.0

App {
	id: autoRebootApp

	property url tileUrl : "AutoRebootTile.qml"
	property url screenUrl : "AutoRebootScreen.qml"
	property url thumbnailIcon: "qrc:/tsc/refresh.png"
	property string settingsFile: "file:///mnt/data/tsc/autoReboot.userSettings.json"
	property string configMsgUuid : ""

	// user settings (defaults match the old fixed behaviour: every 2 days at 03:30)
	property bool rebootEnabled: true
	property int rebootHour: 3
	property int rebootMinute: 30
	property int rebootIntervalDays: 2

	// state shown on the tile and the screen
	property double startTime: 0
	property double nextRestartTime: 0
	property string timeStr
	property string dateStr
	property string lastStart
	property string statusStr

	function init() {
		registry.registerWidget("tile", tileUrl, autoRebootApp, null, {thumbLabel: qsTr("Auto Reboot"), thumbIcon: thumbnailIcon, thumbCategory: "general", thumbWeight: 30, baseTileWeight: 10, baseTileSolarWeight: 10, thumbIconVAlignment: "center"});
		registry.registerWidget("screen", screenUrl, autoRebootApp, "autoRebootScreen");
	}

	Component.onCompleted: {
		startTime = new Date().getTime()
		lastStart = "(laatste start: " + i18n.dateTime(startTime, i18n.date_yes) + " " + i18n.dateTime(startTime, i18n.time_yes) + ")"
		loadSettings()
	}

	function pad2(n) {
		return (n < 10 ? "0" : "") + n
	}

	function loadSettings() {
		var xhr = new XMLHttpRequest()
		xhr.onreadystatechange = function() {
			if (xhr.readyState !== XMLHttpRequest.DONE) return
			if (xhr.responseText && xhr.responseText.length > 0) {
				try {
					var s = JSON.parse(xhr.responseText)
					if (typeof s.enabled === "boolean") rebootEnabled = s.enabled
					if (s.hour >= 0 && s.hour <= 23) rebootHour = s.hour
					if (s.minute >= 0 && s.minute <= 59) rebootMinute = s.minute
					if (s.intervalDays >= 1 && s.intervalDays <= 14) rebootIntervalDays = s.intervalDays
				} catch (e) {
					console.log("AutoReboot: settings file unreadable, using defaults: " + e)
				}
			}
			scheduleNextRestart()
		}
		xhr.open("GET", settingsFile, true)
		xhr.send()
	}

	function saveSettings() {
		var xhr = new XMLHttpRequest()
		xhr.open("PUT", settingsFile)
		xhr.send(JSON.stringify({enabled: rebootEnabled, hour: rebootHour, minute: rebootMinute, intervalDays: rebootIntervalDays}))
	}

	// Called by the settings screen. Saves and recalculates right away.
	function applySettings(enabled, hour, minute, intervalDays) {
		rebootEnabled = enabled
		rebootHour = hour
		rebootMinute = minute
		rebootIntervalDays = intervalDays
		saveSettings()
		scheduleNextRestart()
	}

	// Next restart = first moment at HH:MM that lies at least (interval - 1) days
	// after the last start. Interval 1 = daily, 2 = every other day, and so on.
	// Uses local time, so daylight saving changes are handled by Date itself.
	function scheduleNextRestart() {
		var now = new Date()
		if (now.getFullYear() < 2020) {
			// clock not synced yet right after boot, try again in a minute
			nextRestartTime = 0
			statusStr = "Wacht op juiste tijd"
			timeStr = ""
			dateStr = ""
			return
		}
		if (!rebootEnabled) {
			nextRestartTime = 0
			statusStr = "Uitgeschakeld"
			timeStr = ""
			dateStr = "Uit"
			return
		}
		// start time recorded before the clock was synced is useless
		if (new Date(startTime).getFullYear() < 2020) {
			startTime = now.getTime()
			lastStart = "(gestart rond: " + i18n.dateTime(startTime, i18n.date_yes) + " " + i18n.dateTime(startTime, i18n.time_yes) + ")"
		}
		var base = new Date(startTime)
		var minTime = base.getTime() + (rebootIntervalDays - 1) * 86400000 + 10 * 60000
		if (minTime < now.getTime() + 60000) minTime = now.getTime() + 60000
		var candidate = new Date(base.getFullYear(), base.getMonth(), base.getDate(), rebootHour, rebootMinute, 0, 0)
		while (candidate.getTime() < minTime) {
			candidate = new Date(candidate.getFullYear(), candidate.getMonth(), candidate.getDate() + 1, rebootHour, rebootMinute, 0, 0)
		}
		nextRestartTime = candidate.getTime()
		timeStr = pad2(rebootHour) + ":" + pad2(rebootMinute)
		dateStr = i18n.dateTime(nextRestartTime, i18n.date_yes)
		statusStr = "Volgende: " + dateStr + " " + timeStr
		console.log("AutoReboot: next restart at " + candidate + " (every " + rebootIntervalDays + " day(s) at " + timeStr + ")")
	}

	// Check once a minute instead of one long timer: survives clock
	// corrections (NTP after boot) and settings changes.
	Timer {
		id: checkTimer
		interval: 60000
		running: true
		repeat: true
		onTriggered: {
			if (nextRestartTime === 0) {
				if (statusStr === "Wacht op juiste tijd") scheduleNextRestart()
				return
			}
			if (new Date().getTime() >= nextRestartTime) restartToon()
		}
	}

	function restartToon() {
		if (configMsgUuid === "") {
			// hcb_config not discovered yet, the timer tries again next minute
			console.log("AutoReboot: restart due but hcb_config not found yet, retrying")
			statusStr = "Herstart wacht op systeem"
			return
		}
		console.log("AutoReboot: restarting Toon now")
		statusStr = "Herstarten..."
		var restartToonMessage = bxtFactory.newBxtMessage(BxtMessage.ACTION_INVOKE, configMsgUuid, "specific1", "RequestReboot")
		bxtClient.sendMsg(restartToonMessage)
		if (rebootEnabled) {
			// if the Toon did not go down, try again in 15 minutes
			nextRestartTime = new Date().getTime() + 15 * 60000
		} else {
			// manual restart with automatic restart switched off: no retry
			nextRestartTime = 0
		}
	}

	BxtDiscoveryHandler {
		id: configDiscoHandler
		deviceType: "hcb_config"
		onDiscoReceived: {
			configMsgUuid = deviceUuid
		}
	}
}
