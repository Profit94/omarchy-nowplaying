import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import qs.Commons
import "MusicModel.js" as MusicModel
import "EndRipple.js" as EndRipple

// The bar uses End Ripple while playing and a flat line otherwise.
// The artwork placeholder still uses the original static wave.
Item {
  id: root

  property real iconSize: 16
  property color color: "white"
  property bool playing: false
  property bool moving: false
  property bool raised: false

  readonly property bool animate: playing && moving && visible && !Style.reduceMotion
  readonly property int deviceSize: Math.max(1, Math.round(iconSize * pixelRatio))

  // One device pixel in this item's coordinates. The window knows the real
  // fractional scale (1.25, say); Screen rounds it up to a whole number.
  readonly property real pixelRatio: Window.window && Window.window.devicePixelRatio > 0
    ? Window.window.devicePixelRatio
    : (Screen.devicePixelRatio > 0 ? Screen.devicePixelRatio : 1)
  readonly property real px: 1 / pixelRatio
  readonly property var grid: MusicModel.waveGrid(iconSize * pixelRatio)
  // How far the icon shifts so its own pixels line up with the screen's. The
  // bar can place this item at a fraction of a pixel, which would otherwise
  // blur the flat line across three rows.
  property real snapX: 0
  property real snapY: 0

  function snapToPixels() {
    if (!root.visible) return
    var scene = root.mapToItem(null, 0, 0)
    root.snapX = MusicModel.pixelSnap(scene.x, root.pixelRatio)
    root.snapY = MusicModel.pixelSnap(scene.y, root.pixelRatio)
  }

  function scheduleSnap() { Qt.callLater(root.snapToPixels) }

  // The icon's place on screen moves whenever anything above it moves, such
  // as the bar shifting it over when a neighbouring widget changes width. So
  // every ancestor is watched, and the wave snaps again on the next frame.
  // Qt.callLater folds a burst of moves into one snap.
  property var watchedAncestors: []

  function watchAncestors() {
    unwatchAncestors()
    var watched = []
    for (var item = root.parent; item; item = item.parent) {
      item.xChanged.connect(scheduleSnap)
      item.yChanged.connect(scheduleSnap)
      item.scaleChanged.connect(scheduleSnap)
      item.parentChanged.connect(watchAncestors)
      watched.push(item)
    }
    watchedAncestors = watched
    scheduleSnap()
  }

  function unwatchAncestors() {
    for (var i = 0; i < watchedAncestors.length; i++) {
      var item = watchedAncestors[i]
      if (!item) continue
      // An ancestor can be gone already when the bar is torn down.
      try {
        item.xChanged.disconnect(scheduleSnap)
        item.yChanged.disconnect(scheduleSnap)
        item.scaleChanged.disconnect(scheduleSnap)
        item.parentChanged.disconnect(watchAncestors)
      } catch (error) {}
    }
    watchedAncestors = []
  }

  Component.onCompleted: watchAncestors()
  Component.onDestruction: unwatchAncestors()
  onParentChanged: watchAncestors()
  onXChanged: scheduleSnap()
  onYChanged: scheduleSnap()
  onVisibleChanged: Qt.callLater(snapToPixels)
  onWidthChanged: Qt.callLater(snapToPixels)
  onHeightChanged: Qt.callLater(snapToPixels)
  onPixelRatioChanged: scheduleSnap()

  implicitWidth: iconSize
  implicitHeight: iconSize

  // The bar sizes an icon from what it paints. This fixed box keeps that
  // constant at exactly the icon size, so it is drawn at a scale of one
  // and stays on the pixel grid, and the icon never rescales as it moves.
  Rectangle {
    anchors.fill: parent
    color: "transparent"
  }

  // The clip keeps the shifted drawing inside the fixed box, so the bar never
  // measures it as bigger than the icon size and rescales it.
  Item {
    anchors.fill: parent
    clip: true

    Item {
      id: ripple
      visible: root.playing
      x: root.snapX
      y: root.snapY
      readonly property var grid: EndRipple.grid(root.deviceSize)
      readonly property real distance: grid.travel * root.px
      readonly property real minRingScale: grid.dot / grid.ring
      readonly property int halfCycle: Style.duration(820)
      readonly property int rippleDuration: Style.duration(390)

      Shape {
        opacity: 0.6
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
          strokeColor: root.color
          strokeWidth: ripple.grid.stroke * root.px
          fillColor: "transparent"
          capStyle: ShapePath.FlatCap
          startX: ripple.grid.margin * root.px
          startY: ripple.grid.center * root.px
          PathLine {
            x: (ripple.grid.margin + ripple.grid.track) * root.px
            y: ripple.grid.center * root.px
          }
        }
      }
      EchoRing { id: leftRing; x: (ripple.grid.start - ripple.grid.ring / 2) * root.px }
      EchoRing { id: rightRing; x: leftRing.x + ripple.distance }

      // The track and dot share a snapped y center. Only the dot's horizontal
      // translation is subpixel, so small travel distances don't look stepped.
      Item {
        x: (ripple.grid.start - ripple.grid.dot / 2 +
            (root.animate ? 0 : Math.round(ripple.grid.travel / 2))) * root.px
        y: (ripple.grid.center - ripple.grid.dot / 2) * root.px
        Shape {
          id: dot
          width: ripple.grid.dot * root.px
          height: width
          preferredRendererType: Shape.CurveRenderer
          ShapePath {
            fillColor: root.color
            strokeColor: "transparent"
            PathAngleArc {
              centerX: dot.width / 2
              centerY: centerX
              radiusX: centerX
              radiusY: radiusX
              startAngle: 0
              sweepAngle: 360
            }
          }
        }
      }

      component EchoRing: Shape {
        id: ring
        y: (ripple.grid.center - ripple.grid.ring / 2) * root.px
        width: ripple.grid.ring * root.px
        height: width
        opacity: 0
        visible: root.animate && ripple.grid.ring > ripple.grid.dot
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
          fillColor: "transparent"
          strokeColor: root.color
          strokeWidth: ripple.grid.stroke * root.px
          PathAngleArc {
            centerX: ring.width / 2
            centerY: centerX
            radiusX: (ring.width - ripple.grid.stroke * root.px) / 2
            radiusY: radiusX
            startAngle: 0
            sweepAngle: 360
          }
        }
      }

      // Animators transform the existing shapes in Qt's scene graph.
      SequentialAnimation {
        running: root.animate && ripple.distance > 0
        loops: Animation.Infinite
        onStopped: {
          dot.x = 0
          leftRing.opacity = 0
          rightRing.opacity = 0
        }
        ParallelAnimation {
          XAnimator { target: dot; from: 0; to: ripple.distance; duration: ripple.halfCycle; easing.type: Easing.InOutSine }
          ScaleAnimator { target: leftRing; from: ripple.minRingScale; to: 1; duration: ripple.rippleDuration; easing.type: Easing.OutCubic }
          OpacityAnimator { target: leftRing; from: 0.72; to: 0; duration: ripple.rippleDuration }
        }
        ParallelAnimation {
          XAnimator { target: dot; from: ripple.distance; to: 0; duration: ripple.halfCycle; easing.type: Easing.InOutSine }
          ScaleAnimator { target: rightRing; from: ripple.minRingScale; to: 1; duration: ripple.rippleDuration; easing.type: Easing.OutCubic }
          OpacityAnimator { target: rightRing; from: 0.72; to: 0; duration: ripple.rippleDuration }
        }
      }
    }

    Shape {
      visible: !root.playing
      x: root.snapX
      y: root.snapY
      width: parent.width
      height: parent.height
      preferredRendererType: Shape.CurveRenderer

      ShapePath {
        fillColor: "transparent"
        strokeColor: root.color
        strokeWidth: root.grid.stroke * root.px
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: MusicModel.wavePath(root.grid, root.raised ? 1 : 0, 0, root.px) }
      }
    }
  }
}
