import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../../data/patient_twin_metrics.dart';

/// Gender enum to distinguish patient models
enum PatientGender { male, female }

/// Card chrome colors for the digital twin stage.
abstract final class TwinStageColors {
  static const canvasGray = Color(0xFF2E3238);
  static const canvasGrayDark = Color(0xFF25282D);
  static const canvasGrayDeep = Color(0xFF1E2126);
  static const stageMid = Color(0xFF323840);
  static const stageGlow = Color(0xFF3D4550);
  
  // Male Accent (Cyan/Teal)
  static const maleAccent = Color(0xFF5EEAD4);
  
  // Female Accent (Soft Pink/Purple)
  static const femaleAccent = Color(0xFFF472B6);

  static const accentSoft = Color(0xFF94A3B8);
  static const hudLine = Color(0x44FFFFFF);

  static Color getAccent(PatientGender gender) {
    return gender == PatientGender.male ? maleAccent : femaleAccent;
  }
}

/// male_body.gltf or female_body.gltf — interactive orbit.
class BodyGltfViewer extends StatelessWidget {
  const BodyGltfViewer({
    super.key,
    this.compact = false,
    this.gender = PatientGender.male,
    this.enableSciHotspots = true,
    this.metrics,
    this.egfr = 90,
    this.kidneyFooter,
    this.perfusionLabel,
    this.heartFooter,
  });

  final bool compact;
  final PatientGender gender;
  final bool enableSciHotspots;
  final PatientTwinMetrics? metrics;
  final int egfr;
  final String? kidneyFooter;
  final String? perfusionLabel;
  final String? heartFooter;

  String get _asset => gender == PatientGender.male
      ? 'assets/3d/body/scene.glb'
      : 'assets/3d/female_body/scene.glb';


  String _getFrameJs() {
    final m = metrics;
    final hr = m?.heartRateBpm ?? 84;
    final temp = m?.temperatureC.toStringAsFixed(1) ?? '37.0';
    final spo2 = m?.spo2 ?? 98;
    final gfr = egfr;
    final tempAlert = (m?.temperatureC ?? 37) >= 38 ? 'Alert: Elevated (Monitor)' : 'Stable · within range';
    final tempColor = (m?.temperatureC ?? 37) >= 38 ? '#F87171' : '#5EEAD4';
    final kidneyNote = _js(kidneyFooter ?? 'Function: Optimal');
    final perfusion = _js(perfusionLabel ?? 'Perfusion Index: 3.4');
    final heartNote = _js(heartFooter ?? 'Variance: ±2.1% | Stable');

    return '''
(function () {
  const mv = document.querySelector('model-viewer#ckm-twin-body');
  if (!mv) return;
  const enableSciHotspots = ${enableSciHotspots ? 'true' : 'false'};

  const fitFullBody = () => {
    try {
      const dim = mv.getDimensions();
      const ctr = mv.getBoundingBoxCenter();
      const aspect = mv.clientWidth / Math.max(mv.clientHeight, 1);
      const portrait = aspect < 0.92;

      const fovDeg = portrait ? 54 : 50;
      const padY = portrait ? 1.22 : 1.14;
      const padX = 1.10;
      const fovRad = (fovDeg * Math.PI) / 180;

      const distY = (dim.y * padY) / (2 * Math.tan(fovRad / 2));
      const distX = (dim.x * padX) / (2 * Math.tan(fovRad / 2) * aspect);
      const radius = Math.max(distY, distX, dim.y * 0.85).toFixed(3);

      mv.fieldOfView = fovDeg + 'deg';
      mv.cameraTarget =
        ctr.x.toFixed(3) + 'm ' + ctr.y.toFixed(3) + 'm ' + ctr.z.toFixed(3) + 'm';
      mv.cameraOrbit = '0deg 90deg ' + radius + 'm';

      const mats = mv.model && mv.model.materials;
      if (mats) {
        for (let i = 0; i < mats.length; i++) {
          const mat = mats[i];
          const pbr = mat.pbrMetallicRoughness;
          if (!pbr) continue;
          pbr.setBaseColorFactor([0.94, 0.96, 0.99, 1.0]);
          pbr.setMetallicFactor(0.2);
          pbr.setRoughnessFactor(0.18);
          try { mat.setAlphaMode('OPAQUE'); } catch (e) {}
        }
      }
      mv.jumpCameraToGoal();
    } catch (e) {}
  };

  const addHotspots = () => {
    if (!enableSciHotspots) return;
    // Check if hotspots already exist to prevent duplicates on resize/re-render
    if (mv.querySelector('.sci-hotspot')) return;

    // SVG Icons
    const heartIcon = '<svg class="sci-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path></svg>';
    const tempIcon = '<svg class="sci-icon" style="color:#F87171" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 14.76V3.5a2.5 2.5 0 0 0-5 0v11.26a4.5 4.5 0 1 0 5 0z"></path></svg>';
    const lungIcon = '<svg class="sci-icon" style="color:#38BDF8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8z"></path><path d="M12 6v6l4 2"></path></svg>'; // Generic medical gauge/lung placeholder
    const kidneyIcon = '<svg class="sci-icon" style="color:#FDE047" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18.36 6.64a9 9 0 1 1-12.73 0"></path><line x1="12" y1="2" x2="12" y2="12"></line></svg>'; // Stylized filter/kidney placeholder

    const hotspots = `
      <button slot="hotspot-heart" class="sci-hotspot" data-position="0 1.42 0.09" data-normal="0 0 1">
        <div class="icon-wrapper">\${heartIcon}</div>
        <div class="sci-card">
          <div class="sci-header">
            <div style="display:flex; gap:6px; align-items:center;">\${heartIcon} <span class="sci-title">HEART RATE</span></div>
            <span class="sci-value">$hr <small>BPM</small></span>
          </div>
          <div class="sci-chart">
            <div class="bar" style="height: 40%"></div>
            <div class="bar" style="height: 60%"></div>
            <div class="bar" style="height: 30%"></div>
            <div class="bar" style="height: 80%"></div>
            <div class="bar" style="height: 50%"></div>
            <div class="bar" style="height: 90%"></div>
            <div class="bar" style="height: 70%"></div>
          </div>
          <div class="sci-footer">$heartNote</div>
        </div>
      </button>
      
      <button slot="hotspot-head" class="sci-hotspot" data-position="0 1.68 0.08" data-normal="0 0 1">
        <div class="icon-wrapper">\${tempIcon}</div>
        <div class="sci-card">
          <div class="sci-header">
            <div style="display:flex; gap:6px; align-items:center;">\${tempIcon} <span class="sci-title">CORE TEMP</span></div>
            <span class="sci-value" style="color: $tempColor;">$temp <small>°C</small></span>
          </div>
          <div class="sci-trend">
            <svg viewBox="0 0 100 20" preserveAspectRatio="none">
               <polyline fill="none" stroke="#F87171" stroke-width="2" points="0,15 20,15 40,5 60,10 80,5 100,2" />
            </svg>
          </div>
          <div class="sci-footer" style="color: $tempColor;">$tempAlert</div>
        </div>
      </button>
      
      <button slot="hotspot-lung" class="sci-hotspot" data-position="0.12 1.38 0.08" data-normal="1 0 1">
        <div class="icon-wrapper">\${lungIcon}</div>
        <div class="sci-card">
          <div class="sci-header">
            <div style="display:flex; gap:6px; align-items:center;">\${lungIcon} <span class="sci-title">SpO2 LEVEL</span></div>
            <span class="sci-value" style="color:#38BDF8">$spo2 <small>%</small></span>
          </div>
          <div class="sci-chart">
             <div class="bar" style="background: linear-gradient(180deg, #38BDF8 0%, rgba(56,189,248,0.2) 100%); height: 98%"></div>
             <div class="bar" style="background: linear-gradient(180deg, #38BDF8 0%, rgba(56,189,248,0.2) 100%); height: 97%"></div>
             <div class="bar" style="background: linear-gradient(180deg, #38BDF8 0%, rgba(56,189,248,0.2) 100%); height: 98%"></div>
             <div class="bar" style="background: linear-gradient(180deg, #38BDF8 0%, rgba(56,189,248,0.2) 100%); height: 99%"></div>
             <div class="bar" style="background: linear-gradient(180deg, #38BDF8 0%, rgba(56,189,248,0.2) 100%); height: 98%"></div>
          </div>
          <div class="sci-footer" style="color:#38BDF8">$perfusion</div>
        </div>
      </button>
      
      <button slot="hotspot-kidney" class="sci-hotspot" data-position="-0.08 1.15 -0.05" data-normal="-1 0 -1">
        <div class="icon-wrapper">\${kidneyIcon}</div>
        <div class="sci-card">
          <div class="sci-header">
            <div style="display:flex; gap:6px; align-items:center;">\${kidneyIcon} <span class="sci-title">GFR (KIDNEY)</span></div>
            <span class="sci-value" style="color:#FDE047">$gfr <small>mL/min</small></span>
          </div>
          <div class="sci-trend">
            <svg viewBox="0 0 100 20" preserveAspectRatio="none">
               <polyline fill="none" stroke="#FDE047" stroke-width="2" points="0,10 20,12 40,8 60,14 80,10 100,11" />
            </svg>
          </div>
          <div class="sci-footer" style="color:#FDE047">$kidneyNote</div>
        </div>
      </button>
    `;
    mv.insertAdjacentHTML('beforeend', hotspots);
    
    // Add interaction listeners
    setTimeout(() => {
      const spots = mv.querySelectorAll('.sci-hotspot');
      spots.forEach(s => {
        s.addEventListener('click', (e) => {
          e.preventDefault();
          // Collapse others
          spots.forEach(other => {
            if (other !== s) other.classList.remove('expanded');
          });
          // Toggle current
          s.classList.toggle('expanded');
        });
      });
      // Click outside to close
      mv.addEventListener('mousedown', (e) => {
        if (!e.target.closest('.sci-hotspot')) {
          spots.forEach(s => s.classList.remove('expanded'));
        }
      });
    }, 150);
  };

  const boot = () => {
    fitFullBody();
    addHotspots();
    mv.addEventListener('resize', fitFullBody);
  };

  if (mv.loaded) boot();
  else mv.addEventListener('load', boot, { once: true });
})();
''';
  }

  static String _js(String value) =>
      value.replaceAll('\\', '\\\\').replaceAll("'", "\\'");

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 2 : 6,
        vertical: compact ? 4 : 8,
      ),
      child: ModelViewer(
        id: 'ckm-twin-body',
        src: _asset,
        alt: 'Digital twin \${gender.name} model',
        ar: false,
        autoRotate: false,
        autoPlay: false,
        cameraControls: true,
        disablePan: false,
        disableZoom: false,
        disableTap: true,
        interactionPrompt: InteractionPrompt.auto,
        backgroundColor: Colors.transparent,
        loading: Loading.eager,
        reveal: Reveal.auto,
        environmentImage: 'neutral',
        exposure: compact ? 1.35 : 1.2,
        shadowIntensity: 1.0,
        shadowSoftness: 1.0,
        cameraOrbit: '0deg 90deg auto',
        cameraTarget: 'auto auto auto',
        fieldOfView: '52deg',
        minCameraOrbit: 'auto 72deg auto',
        maxCameraOrbit: 'auto 98deg auto',
        minFieldOfView: '40deg',
        maxFieldOfView: '58deg',
        interpolationDecay: 120,
        debugLogging: false,
        relatedJs: _getFrameJs(),
        relatedCss: '''
          html, body {
            margin: 0;
            padding: 0;
            width: 100%;
            height: 100%;
            background: transparent;
            overflow: hidden;
          }
          model-viewer#ckm-twin-body {
            --poster-color: transparent;
            --progress-bar-color: #5EEAD4;
            --interaction-prompt-color: #94A3B8;
            width: 100% !important;
            height: 100% !important;
            min-height: 320px;
            background: transparent !important;
            touch-action: none;
            cursor: grab;
            display: block;
          }
          model-viewer#ckm-twin-body:active {
            cursor: grabbing;
          }
          
          /* Scientific Hotspots CSS (Interactive Icons -> Cards) */
          .sci-hotspot {
            background: rgba(15, 23, 42, 0.85);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border: 2px solid rgba(94, 234, 212, 0.5);
            border-radius: 50%;
            width: 38px;
            height: 38px;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
            font-family: 'Inter', system-ui, sans-serif;
            box-shadow: 0 0 16px rgba(0, 0, 0, 0.6), inset 0 0 12px rgba(94, 234, 212, 0.2);
            pointer-events: auto;
            cursor: pointer;
            transition: all 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
            overflow: hidden;
            padding: 0;
            position: relative;
          }

          .sci-hotspot::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; bottom: 0;
            border-radius: 50%;
            animation: pulseRing 2s infinite cubic-bezier(0.4, 0, 0.2, 1);
            box-shadow: 0 0 0 0 rgba(94, 234, 212, 0.6);
          }

          .sci-hotspot.expanded {
            width: 200px;
            height: auto;
            border-radius: 12px;
            padding: 12px 16px;
            border: 1px solid rgba(94, 234, 212, 0.4);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.7), inset 0 0 16px rgba(94, 234, 212, 0.1);
          }

          .sci-hotspot.expanded::before {
            display: none;
          }

          .icon-wrapper {
            position: absolute;
            top: 50%; left: 50%;
            transform: translate(-50%, -50%);
            display: flex;
            align-items: center;
            justify-content: center;
            transition: opacity 0.2s ease, transform 0.4s ease;
          }

          .sci-icon {
            width: 20px;
            height: 20px;
            color: #5EEAD4;
            filter: drop-shadow(0 0 4px currentColor);
          }

          .sci-hotspot.expanded .icon-wrapper {
            opacity: 0;
            transform: translate(-50%, -50%) scale(0.5);
            pointer-events: none;
          }

          .sci-card {
            opacity: 0;
            pointer-events: none;
            display: none;
            width: 100%;
            transform: translateY(10px);
            transition: all 0.3s ease;
          }

          .sci-hotspot.expanded .sci-card {
            display: block;
            opacity: 1;
            pointer-events: auto;
            transform: translateY(0);
            animation: fadeUpIn 0.4s ease forwards;
            animation-delay: 0.15s;
          }

          .sci-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            margin-bottom: 8px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            padding-bottom: 6px;
          }

          .sci-header .sci-icon {
            width: 14px;
            height: 14px;
            filter: none;
          }

          .sci-title {
            font-size: 11px;
            letter-spacing: 1.2px;
            color: #94A3B8;
            font-weight: 600;
            text-transform: uppercase;
          }

          .sci-value {
            font-size: 18px;
            font-weight: 700;
            color: #5EEAD4;
            line-height: 1;
            text-shadow: 0 0 10px rgba(94, 234, 212, 0.5);
          }

          .sci-value small {
            font-size: 11px;
            font-weight: 500;
            opacity: 0.8;
          }

          .sci-chart {
            display: flex;
            align-items: flex-end;
            height: 24px;
            gap: 3px;
            margin-bottom: 8px;
          }

          .sci-chart .bar {
            flex: 1;
            background: linear-gradient(180deg, #5EEAD4 0%, rgba(94, 234, 212, 0.2) 100%);
            border-radius: 2px 2px 0 0;
            animation: pulseBar 2s infinite alternate ease-in-out;
            box-shadow: 0 0 5px rgba(94, 234, 212, 0.3);
          }

          .sci-chart .bar:nth-child(even) {
            animation-delay: 0.5s;
          }

          .sci-trend {
            height: 24px;
            margin-bottom: 8px;
            filter: drop-shadow(0 0 4px rgba(248, 113, 113, 0.5));
          }

          .sci-trend svg {
            width: 100%;
            height: 100%;
            overflow: visible;
          }

          .sci-footer {
            font-size: 10px;
            color: #CBD5E1;
            text-align: right;
            font-weight: 500;
            opacity: 0.8;
          }

          @keyframes pulseBar {
            0% { opacity: 0.6; transform: scaleY(0.9); transform-origin: bottom; }
            100% { opacity: 1; transform: scaleY(1.1); transform-origin: bottom; }
          }

          @keyframes pulseRing {
            0% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(94, 234, 212, 0.7); }
            70% { transform: scale(1); box-shadow: 0 0 0 12px rgba(94, 234, 212, 0); }
            100% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(94, 234, 212, 0); }
          }

          @keyframes fadeUpIn {
            from { opacity: 0; transform: translateY(8px); }
            to { opacity: 1; transform: translateY(0); }
          }
        ''',
      ),
    );
  }
}

/// Radial spotlight + floor glow behind the 3D body.
class TwinBodyStage extends StatelessWidget {
  const TwinBodyStage({
    super.key,
    required this.child,
    this.gender = PatientGender.male,
    this.minimal = false,
  });

  final Widget child;
  final PatientGender gender;
  final bool minimal;

  @override
  Widget build(BuildContext context) {
    final accentColor = TwinStageColors.getAccent(gender);

    if (minimal) {
      return Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.1),
                radius: 0.92,
                colors: [
                  TwinStageColors.stageGlow.withValues(alpha: 0.5),
                  TwinStageColors.stageMid,
                  TwinStageColors.canvasGrayDark,
                  TwinStageColors.canvasGrayDeep,
                ],
                stops: const [0.0, 0.32, 0.68, 1.0],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.18),
                radius: 0.5,
                colors: [
                  accentColor.withValues(alpha: 0.14),
                  accentColor.withValues(alpha: 0.04),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _HoloGridPainter(
                color: accentColor.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 64,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    accentColor.withValues(alpha: 0.08),
                    accentColor.withValues(alpha: 0.22),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(
              child: Container(
                width: 110,
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.35),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ],
                  gradient: RadialGradient(
                    colors: [
                      accentColor.withValues(alpha: 0.45),
                      accentColor.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.08),
              radius: 0.95,
              colors: [
                TwinStageColors.stageGlow.withValues(alpha: 0.55),
                TwinStageColors.stageMid,
                TwinStageColors.canvasGrayDark,
                TwinStageColors.canvasGrayDeep,
              ],
              stops: const [0.0, 0.38, 0.72, 1.0],
            ),
          ),
        ),
        // Holographic Grid Background
        Positioned.fill(
          child: CustomPaint(
            painter: _HoloGridPainter(
              color: accentColor.withValues(alpha: 0.08),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 80,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  accentColor.withValues(alpha: 0.05),
                  accentColor.withValues(alpha: 0.15),
                ],
              ),
            ),
          ),
        ),
        // Floor Light Disc
        Positioned(
          left: 0,
          right: 0,
          bottom: 10,
          child: Center(
            child: Container(
              width: 160,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.3),
                  width: 1.5,
                ),
                gradient: RadialGradient(
                  colors: [
                    accentColor.withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.25),
                    blurRadius: 32,
                    spreadRadius: 8,
                  ),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _HoloGridPainter extends CustomPainter {
  final Color color;
  _HoloGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const double spacing = 40.0;
    
    // Draw vertical lines
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    // Draw horizontal lines
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
