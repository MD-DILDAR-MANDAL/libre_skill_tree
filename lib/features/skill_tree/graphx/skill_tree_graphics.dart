import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:graphx/graphx.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_icons.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

typedef OnSkillNodeTap = void Function(String nodeId);

class SkillTreeSceneController {
  SkillTreeScene? _scene;

  void _attach(SkillTreeScene scene) {
    _scene = scene;
  }

  void zoomBy(double factor) => _scene?.zoomBy(factor);
  void resetView() => _scene?.resetView();
  void focusOnNode(String nodeId, {double targetScale = 1.0}) =>
      _scene?.focusOnNode(nodeId, targetScale: targetScale);
}

class SkillTreeScene extends GSprite {
  final SkillTreeModel tree;
  final OnSkillNodeTap onNodeTap;
  final bool enableZoom;
  final double initialCameraScale;
  final String? highlightNodeId;
  final Set<String>? dimmedNodeIds;
  final Color labelBackgroundColor;
  final Color nodeInnerFillColor;
  final SkillTreeSceneController? controller;

  SkillTreeScene(
    this.tree, {
    required this.onNodeTap,
    this.enableZoom = true,
    this.initialCameraScale = 0.72,
    this.highlightNodeId,
    this.dimmedNodeIds,
    this.labelBackgroundColor = AppColors.appBackground,
    this.nodeInnerFillColor = AppColors.backgroundDark,
    this.controller,
  });

  late GSprite camera;
  late GSprite nodesLayer;
  late GSprite edgesLayer;

  @override
  void addedToStage() {
    controller?._attach(this);

    camera = addChild(GSprite());
    // Draw edges below nodes.
    edgesLayer = camera.addChild(GSprite());
    nodesLayer = camera.addChild(GSprite());

    camera.scale = initialCameraScale;
    buildNodes();
    buildEdges();
    Future.microtask(_centerTree);
    _enablePanAndZoom();
  }

  void zoomBy(double factor) {
    if (stage == null) return;
    final oldScale = camera.scale;
    final newScale = (oldScale * factor).clamp(0.25, 2.5);
    if (newScale == oldScale) return;

    // Zoom around viewport center.
    final cx = stage!.stageWidth / 2;
    final cy = stage!.stageHeight / 2;
    final ratio = newScale / oldScale;
    camera.x = cx - (cx - camera.x) * ratio;
    camera.y = cy - (cy - camera.y) * ratio;
    camera.scale = newScale;
  }

  void resetView() {
    camera.scale = initialCameraScale;
    _centerTree();
  }

  void focusOnNode(String nodeId, {double targetScale = 1.05}) {
    if (stage == null || stage!.stageWidth <= 0) return;
    final target = nodesLayer.getChildByName(nodeId);
    if (target == null) return;

    final clampedScale = targetScale.clamp(0.4, 2.2);
    final destX = stage!.stageWidth / 2 - target.x * clampedScale;
    final destY = stage!.stageHeight / 2 - target.y * clampedScale;

    camera.tween(
      duration: 0.4,
      x: destX,
      y: destY,
      scaleX: clampedScale,
      scaleY: clampedScale,
      ease: GEase.easeInOut,
    );
  }

  void buildNodes() {
    for (final skill in tree.nodes) {
      final isDimmed =
          dimmedNodeIds != null && dimmedNodeIds!.contains(skill.id);
      final node = nodesLayer.addChild(
        SkillNode(
          nodeId: skill.id,
          label: skill.title,
          level: skill.level,
          locked: skill.locked,
          iconKey: skill.iconKey,
          labelBackgroundColor: labelBackgroundColor,
          innerFillColor: nodeInnerFillColor,
          checklistDone: skill.checklist.where((item) => item.done).length,
          checklistTotal: skill.checklist.length,
          highlight: highlightNodeId == skill.id,
          dimmed: isDimmed,
          onNodeTap: onNodeTap,
        ),
      );
      node.x = skill.x;
      node.y = skill.y;
      node.name = skill.id;
    }
  }

  void buildEdges() {
    final nodeMap = <String, SkillNodeModel>{
      for (final node in tree.nodes) node.id: node,
    };

    for (final edge in tree.edges) {
      final fromObj = nodesLayer.getChildByName(edge.fromNodeId);
      final toObj = nodesLayer.getChildByName(edge.toNodeId);
      final fromModel = nodeMap[edge.fromNodeId];
      final toModel = nodeMap[edge.toNodeId];
      if (fromObj == null || toObj == null || fromModel == null || toModel == null) {
        continue;
      }
      _drawEdge(fromObj, toObj, fromModel, toModel);
    }
  }

  void _drawEdge(
    GDisplayObject a,
    GDisplayObject b,
    SkillNodeModel fromModel,
    SkillNodeModel toModel,
  ) {
    final edge = edgesLayer.addChild(GShape());
    final isLockedTarget = tree.enforceLocks && toModel.locked;
    final lineColor = isLockedTarget
        ? AppColors.lockedBorder.withValues(alpha: 0.55)
        : AppColors.levelColor(fromModel.level).withValues(alpha: 0.9);

    edge.graphics
        .lineStyle(isLockedTarget ? 2.5 : 3.5, lineColor)
        .moveTo(a.x, a.y)
        .lineTo(b.x, b.y)
        .endFill();

    // Small arrowhead pointing toward the dependent node to clarify DAG direction.
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist > 60) {
      final ux = dx / dist;
      final uy = dy / dist;
      final tipX = b.x - ux * 46;
      final tipY = b.y - uy * 46;
      final arrowSize = isLockedTarget ? 7.0 : 9.0;
      final px = -uy * arrowSize * 0.65;
      final py = ux * arrowSize * 0.65;

      edge.graphics
          .beginFill(lineColor)
          .moveTo(tipX, tipY)
          .lineTo(tipX - ux * arrowSize + px, tipY - uy * arrowSize + py)
          .lineTo(tipX - ux * arrowSize - px, tipY - uy * arrowSize - py)
          .lineTo(tipX, tipY)
          .endFill();
    }
  }

  void _centerTree() {
    if (stage == null || stage!.stageWidth <= 0) {
      stage?.onEnterFrame.addOnce((_) => _centerTree());
      return;
    }

    if (tree.nodes.isEmpty) {
      camera.x = stage!.stageWidth / 2;
      camera.y = stage!.stageHeight / 2;
      return;
    }

    double minX = tree.nodes.first.x;
    double maxX = tree.nodes.first.x;
    double minY = tree.nodes.first.y;
    double maxY = tree.nodes.first.y;
    for (final node in tree.nodes) {
      if (node.x < minX) minX = node.x;
      if (node.x > maxX) maxX = node.x;
      if (node.y < minY) minY = node.y;
      if (node.y > maxY) maxY = node.y;
    }

    final centerX = (minX + maxX) / 2;
    final centerY = (minY + maxY) / 2;

    camera.x = stage!.stageWidth / 2 - centerX * camera.scale;
    camera.y = stage!.stageHeight / 2 - centerY * camera.scale;
  }

  void _enablePanAndZoom() {
    double lastX = 0;
    double lastY = 0;
    bool isDragging = false;

    stage!.onMouseDown.add((e) {
      if (e.target == stage || e.target == camera || e.target == edgesLayer) {
        isDragging = true;
        lastX = e.stageX;
        lastY = e.stageY;
      }
    });

    stage!.onMouseMove.add((e) {
      if (isDragging) {
        final dx = e.stageX - lastX;
        final dy = e.stageY - lastY;
        camera.x += dx;
        camera.y += dy;
        lastX = e.stageX;
        lastY = e.stageY;
      }
    });

    stage!.onMouseUp.add((e) {
      isDragging = false;
    });

    stage!.onMouseScroll.add((e) {
      if (!enableZoom) return;
      final double delta = e.scrollDelta.y;
      final double scaleAmount = delta > 0 ? 0.9 : 1.1;
      zoomBy(scaleAmount);
    });
  }
}

class SkillNode extends GSprite {
  final String nodeId;
  final String label;
  final int level;
  final bool locked;
  final String iconKey;
  final Color labelBackgroundColor;
  final Color innerFillColor;
  final int checklistDone;
  final int checklistTotal;
  final bool highlight;
  final bool dimmed;
  final OnSkillNodeTap onNodeTap;

  late GShape glowRing;
  late GShape bg;

  SkillNode({
    required this.nodeId,
    required this.label,
    required this.level,
    required this.onNodeTap,
    this.locked = false,
    this.iconKey = '',
    this.labelBackgroundColor = AppColors.appBackground,
    this.innerFillColor = AppColors.backgroundDark,
    this.checklistDone = 0,
    this.checklistTotal = 0,
    this.highlight = false,
    this.dimmed = false,
  });

  @override
  void addedToStage() {
    alpha = dimmed ? 0.28 : 1.0;
    const double ringRadius = 40;
    final primaryColor = locked ? AppColors.lockedBorder : AppColors.levelColor(level);
    final accentColor = locked ? AppColors.lockedFill : AppColors.levelAccent(level);
    final levelName = locked ? 'Locked' : AppColors.levelLabel(level);
    final customIcon = iconDataForKey(iconKey);

    // Soft outer glow behind unlocked nodes (stronger for Veteran/Master).
    glowRing = addChild(GShape());
    if (!locked) {
      final glowAlpha = level >= 3 ? 0.36 : level == 2 ? 0.28 : 0.18;
      glowRing.graphics
          .beginGradientFill(
            GradientType.radial,
            [
              accentColor.withValues(alpha: glowAlpha),
              primaryColor.withValues(alpha: 0.0),
            ],
          )
          .drawCircle(0, 0, ringRadius + 20)
          .endFill();
    }

    // Distinct shape per level with gradient fill.
    bg = addChild(GShape());
    bg.graphics
        .beginGradientFill(
          GradientType.linear,
          [accentColor, primaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    _drawLevelShape(bg.graphics, level, ringRadius, locked);
    bg.graphics.endFill();

    // Inner dark badge core so level text is crisp.
    bg.graphics
        .beginFill(locked ? AppColors.lockedFill : innerFillColor)
        .drawCircle(0, 0, ringRadius - 10)
        .endFill();

    bg.graphics
        .lineStyle(2, accentColor.withValues(alpha: locked ? 0.5 : 0.85))
        .drawCircle(0, 0, ringRadius - 10)
        .endFill();

    if (customIcon != null && !locked) {
      final iconText = addChild(
        GText(
          text: String.fromCharCode(customIcon.codePoint),
          textStyle: TextStyle(
            fontFamily: customIcon.fontFamily,
            package: customIcon.fontPackage,
            color: accentColor,
            fontSize: 22,
          ),
        ),
      );
      iconText.alignPivot();
      iconText.y = -7;

      final levelText = addChild(
        GText(
          text: levelName,
          textStyle: TextStyle(
            fontFamily: 'Oxanium',
            color: accentColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      levelText.alignPivot();
      levelText.y = 13;
    } else {
      final levelText = addChild(
        GText(
          text: levelName,
          textStyle: TextStyle(
            fontFamily: 'Oxanium',
            color: locked ? AppColors.textSecondary : accentColor,
            fontSize: locked ? 12 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      levelText.alignPivot();
      levelText.y = 0;
    }

    final formattedLabel = _formatLabel(label);
    final nodeNameText = addChild(
      GText(
        text: formattedLabel,
        textStyle: TextStyle(
          backgroundColor: labelBackgroundColor,
          fontFamily: 'Oxanium',
          color: locked ? AppColors.textSecondary : AppColors.accentAmber,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    nodeNameText.alignPivot();
    nodeNameText.y = 56;

    if (checklistTotal > 0) {
      final badgeText = addChild(
        GText(
          text: '$checklistDone/$checklistTotal',
          textStyle: TextStyle(
            backgroundColor: AppColors.surfaceCard,
            fontFamily: 'Inter',
            color: checklistDone == checklistTotal
                ? AppColors.veteranRing
                : AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      badgeText.alignPivot();
      badgeText.y = 56 + nodeNameText.height / 2 + 12;
    }

    mouseEnabled = true;
    onMouseOver.add((_) => bg.alpha = 0.82);
    onMouseOut.add((_) => bg.alpha = 1.0);
    onMouseDown.add((_) => onNodeTap(nodeId));

    if (highlight) {
      _playLevelUpBurst();
    } else if (!locked) {
      _pulseGlow();
    }
  }

  void _drawLevelShape(
    Graphics graphics,
    int level,
    double radius,
    bool isLocked,
  ) {
    if (isLocked || level == 1) {
      graphics.drawCircle(0, 0, radius);
      return;
    }
    if (level == 0) {
      // Root: rounded diamond/octagon feel
      _drawRegularPolygon(graphics, 8, radius + 1, math.pi / 8);
      return;
    }
    if (level == 2) {
      // Veteran: crisp hexagon
      _drawRegularPolygon(graphics, 6, radius + 3, -math.pi / 2);
      return;
    }
    // Master: 8-point star crown badge
    _drawStar(graphics, 8, radius + 6, radius - 2);
  }

  void _drawRegularPolygon(
    Graphics graphics,
    int sides,
    double radius,
    double startAngle,
  ) {
    for (int i = 0; i <= sides; i++) {
      final angle = startAngle + (2 * math.pi * i) / sides;
      final px = math.cos(angle) * radius;
      final py = math.sin(angle) * radius;
      if (i == 0) {
        graphics.moveTo(px, py);
      } else {
        graphics.lineTo(px, py);
      }
    }
  }

  void _drawStar(
    Graphics graphics,
    int points,
    double outerRadius,
    double innerRadius,
  ) {
    final total = points * 2;
    for (int i = 0; i <= total; i++) {
      final r = i.isEven ? outerRadius : innerRadius;
      final angle = -math.pi / 2 + (math.pi * i) / points;
      final px = math.cos(angle) * r;
      final py = math.sin(angle) * r;
      if (i == 0) {
        graphics.moveTo(px, py);
      } else {
        graphics.lineTo(px, py);
      }
    }
  }

  String _formatLabel(String text) {
    if (text.length <= 15) return text;

    final List<String> words = text.split(' ');
    String result = '';
    String currentLine = '';

    for (final String word in words) {
      if ((currentLine + word).length > 11) {
        if (currentLine.isNotEmpty) {
          result += '${currentLine.trim()}\n';
          currentLine = '';
        }

        String tempWord = word;
        while (tempWord.length > 11) {
          result += '${tempWord.substring(0, 11)}\n';
          tempWord = tempWord.substring(11);
        }
        currentLine = '$tempWord ';
      } else {
        currentLine += '$word ';
      }
    }
    result += currentLine.trim();
    return result;
  }

  void _playLevelUpBurst() {
    scaleX = 0.88;
    scaleY = 0.88;
    glowRing.scaleX = 0.7;
    glowRing.scaleY = 0.7;
    tween(
      duration: 0.35,
      scaleX: 1.12,
      scaleY: 1.12,
      ease: GEase.easeOutBack,
      onComplete: () {
        tween(
          duration: 0.25,
          scaleX: 1.0,
          scaleY: 1.0,
          ease: GEase.easeInOut,
          onComplete: _pulseGlow,
        );
      },
    );
    glowRing.tween(
      duration: 0.45,
      scaleX: 1.45,
      scaleY: 1.45,
      ease: GEase.easeOut,
      onComplete: () {
        glowRing.tween(duration: 0.4, scaleX: 1.0, scaleY: 1.0);
      },
    );
  }

  void _pulseGlow() {
    final targetScale = level >= 3 ? 1.18 : 1.1;
    glowRing.tween(
      duration: 1.3,
      scaleX: targetScale,
      scaleY: targetScale,
      ease: GEase.easeInOut,
      onComplete: () {
        glowRing.tween(
          duration: 1.3,
          scaleX: 1.0,
          scaleY: 1.0,
          ease: GEase.easeInOut,
          onComplete: _pulseGlow,
        );
      },
    );
  }
}
