import QtQuick
import QtQuick.Effects
import qs.Commons as Commons

// The stock lock view plus a date and digital clock at the top.
//
// StockLockView.qml is Omarchy's own LockView.qml, untouched. Everything the
// lock already does — the blurred wallpaper, password field, fingerprint hint,
// failure handling, and the properties the service sets on this view — is
// inherited from it. This file adds presentation only: a soft scrim and a
// two-line clock, both drawn from the active theme.
StockLockView {
  id: view

  // A soft scrim at the top keeps the clock legible over a light wallpaper.
  // It is the theme background fading into the blurred image, so it reads as
  // the same material as the lock field rather than as another surface.
  Rectangle {
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: Math.round(parent.height * 0.42)
    gradient: Gradient {
      GradientStop { position: 0.0; color: Commons.Util.alpha(Commons.Color.background, 0.82) }
      GradientStop { position: 0.55; color: Commons.Util.alpha(Commons.Color.background, 0.62) }
      GradientStop { position: 1.0; color: Commons.Util.alpha(Commons.Color.background, 0.0) }
    }
  }

  // Date and time at the top of the lock. The time leads as one large,
  // monospaced line so it never shifts as the minute turns; the localized
  // date and weekday follow beneath it. Both take their family, scale,
  // spacing, and colors from the theme.
  Column {
    id: clockBlock

    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
    anchors.topMargin: Math.max(Commons.Style.space(40), Math.round(parent.height * 0.085))
    spacing: Commons.Style.space(6)

    // A soft theme-colored shadow carries the type over any wallpaper the
    // scrim leaves bright.
    layer.enabled: true
    layer.effect: MultiEffect {
      shadowEnabled: true
      shadowColor: Commons.Color.background
      shadowBlur: 0.85
      shadowOpacity: 0.55
      shadowVerticalOffset: Math.round(Commons.Style.space(2))
      blurMax: 48
    }

    readonly property var labelLocale: Qt.locale(Commons.I18n.formatLocale)
    property date now: new Date()

    // Qt's long date pattern carries the weekday, so pull the weekday tokens
    // out and tidy the punctuation they leave behind. The weekday then reads
    // once, beside the date, in the language's own form.
    function dateOnly(value) {
      var pattern = String(labelLocale.dateFormat(Locale.LongFormat))
      pattern = pattern.replace(/dddd/g, "").replace(/ddd/g, "")
      pattern = pattern.replace(/^[\s,،]+|[\s,،]+$/g, "")
      pattern = pattern.replace(/\s*,\s*,/g, ", ").replace(/\s{2,}/g, " ")
      return value.toLocaleDateString(labelLocale, pattern)
    }

    // QML counts Sunday as 0; Qt's locale names count it as 7.
    function weekdayName(value) {
      var day = value.getDay()
      return labelLocale.standaloneDayName(day === 0 ? 7 : day, Locale.LongFormat)
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      textFormat: Text.PlainText
      text: clockBlock.now.toLocaleTimeString(clockBlock.labelLocale, Locale.ShortFormat)
      color: Commons.Color.lock.text
      font.family: Commons.Style.font.family
      font.pixelSize: Math.round(Commons.Style.font.display * 3.5)
      font.weight: Font.Normal
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      textFormat: Text.PlainText
      text: clockBlock.dateOnly(clockBlock.now) + "  ·  " + clockBlock.weekdayName(clockBlock.now)
      color: Commons.Color.lock.text
      opacity: 0.82
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.subtitle
      font.letterSpacing: Math.round(Commons.Style.font.subtitle * 0.1)
    }

    // Tick while the lock is up, and once as it opens so a clock left from an
    // earlier lock is corrected at once. It ticks every second so a resume
    // from suspend is reflected too, but reassigns the date only when a field
    // the label prints actually changes — the clock shows minutes, so most
    // ticks repaint nothing. Between locks it costs no wakeups.
    Timer {
      interval: 1000
      repeat: true
      running: view.loadBackground || view.inputEnabled
      triggeredOnStart: true
      onTriggered: {
        var next = new Date()
        var current = clockBlock.now
        if (next.getMinutes() !== current.getMinutes()
            || next.getHours() !== current.getHours()
            || next.getDate() !== current.getDate()) {
          clockBlock.now = next
        }
      }
    }
  }
}
