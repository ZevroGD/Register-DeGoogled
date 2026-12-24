import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A rounded pane that bends what is behind it. Where the renderer cannot run
/// the shader it is frosted glass.
class LiquidGlass extends StatefulWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.radius = 28,
    this.tint,
    this.lens = false,
  });

  /// The colour in the glass. Popups use the surface colour.
  final Color? tint;

  /// A small glass like the knob of a switch: it bends more, has a brighter
  /// rim and casts a smaller shadow.
  final bool lens;

  final Widget child;
  final double radius;

  static const shader = 'shaders/liquid_glass.frag';

  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  /// Loads the shader early, so that the first glass does not have to wait.
  static Future<void> preload() {
    if (!ui.ImageFilter.isShaderFilterSupported) return Future.value();
    return _loading ??= ui.FragmentProgram.fromAsset(shader).then((program) {
      _program = program;
    });
  }

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> {
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    if (!ui.ImageFilter.isShaderFilterSupported) return;
    _shader = LiquidGlass._program?.fragmentShader();
    if (_shader != null) return;
    LiquidGlass.preload().then((_) {
      if (mounted) {
        setState(() => _shader = LiquidGlass._program?.fragmentShader());
      }
    });
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shader = _shader;
    // Tiles inside draw their ink on this, above the colour of the pane.
    final child =
        Material(type: MaterialType.transparency, child: widget.child);
    final rounded = BorderRadius.circular(widget.radius);
    // Depth: a soft shadow below and a faint glow around. Both stay outside
    // the pane, or the glass would see them behind itself.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: rounded,
        boxShadow: [
          BoxShadow(
            color: const Color(0x47000000),
            blurRadius: widget.lens ? 8 : 28,
            offset: Offset(0, widget.lens ? 3 : 9),
            blurStyle: BlurStyle.outer,
          ),
          const BoxShadow(
            color: Color(0x17BFCCFF),
            blurRadius: 14,
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: rounded,
        child: shader == null
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: ColoredBox(
                  color: widget.tint ??
                      colors.surfaceContainerHigh.withValues(alpha: 0.82),
                  child: child,
                ),
              )
            : _Refraction(
                shader: shader,
                radius: widget.radius,
                lens: widget.lens,
                tint: widget.tint ??
                    colors.surfaceContainerHigh.withValues(alpha: 0.6),
                pixelRatio: MediaQuery.devicePixelRatioOf(context),
                // The glass moves while the dialog opens.
                moving: ModalRoute.of(context)?.animation,
                child: child,
              ),
      ),
    );
  }
}

class _Refraction extends SingleChildRenderObjectWidget {
  const _Refraction({
    required this.shader,
    required this.radius,
    required this.lens,
    required this.tint,
    required this.pixelRatio,
    required this.moving,
    required super.child,
  });

  final ui.FragmentShader shader;
  final double radius;
  final bool lens;
  final Color tint;
  final double pixelRatio;
  final Listenable? moving;

  @override
  _RenderRefraction createRenderObject(BuildContext context) =>
      _RenderRefraction(this);

  @override
  void updateRenderObject(BuildContext context, _RenderRefraction object) =>
      object.update(this);
}

class _RenderRefraction extends RenderProxyBox {
  _RenderRefraction(this._glass);

  _Refraction _glass;

  void update(_Refraction value) {
    if (attached) {
      _glass.moving?.removeListener(markNeedsPaint);
      value.moving?.addListener(markNeedsPaint);
    }
    _glass = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _glass.moving?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _glass.moving?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final rect =
        MatrixUtils.transformRect(getTransformTo(null), Offset.zero & size);
    final ratio = _glass.pixelRatio;
    final tint = _glass.tint;
    // Floats 0 and 1 are the size of the backdrop, which the engine fills in.
    final values = [
      rect.left * ratio,
      rect.top * ratio,
      rect.width * ratio,
      rect.height * ratio,
      _glass.radius * ratio,
      ratio,
      tint.r,
      tint.g,
      tint.b,
      tint.a,
      if (_glass.lens) 1.0 else 0.0,
    ];
    for (var i = 0; i < values.length; i++) {
      _glass.shader.setFloat(i + 2, values[i]);
    }
    final filter = ui.ImageFilter.shader(_glass.shader);
    final pane = (layer as BackdropFilterLayer?) ?? BackdropFilterLayer();
    pane.filter = filter;
    context.pushLayer(pane, super.paint, offset);
    layer = pane;
  }
}
