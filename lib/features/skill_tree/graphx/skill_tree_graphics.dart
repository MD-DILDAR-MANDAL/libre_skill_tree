import 'package:flutter/material.dart';
import 'package:graphx/graphx.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

typedef OnSkillNodeTap = void Function(String nodeId);

class SkillTreeScene extends GSprite {
  final SkillTreeModel tree;
  final OnSkillNodeTap onNodeTap;
  final bool enableZoom;
  final double initialCameraScale;

  double initialDistance = 0;
  double initialScale = 1.0;

  SkillTreeScene(
    this.tree, {
    required this.onNodeTap,
    this.enableZoom = true,
    this.initialCameraScale = 0.6,
  });

  late GSprite camera;
  late GSprite nodesLayer;
  late GSprite edgesLayer;

  @override
  void addedToStage() {
    camera = addChild(GSprite());
    // Note: To ensure lines are UNDER nodes, add edgesLayer first
    edgesLayer = camera.addChild(GSprite());
    nodesLayer = camera.addChild(GSprite());

    camera.scale = initialCameraScale;
    buildNodes();
    buildEdges();
    Future.microtask(_centerRoot);
    _enablePanAndZoom();
  }

  void buildNodes() {
    for (var skill in tree.nodes) {
      final node = nodesLayer.addChild(
        SkillNode(
          nodeId: skill.id,
          label: skill.title,
          level: skill.level,
          onNodeTap: onNodeTap,
        ),
      );
      node.x = skill.x;
      node.y = skill.y;
      node.name = skill.id;
    }
  }

  void buildEdges() {
    for (var edge in tree.edges) {
      final from = nodesLayer.getChildByName(edge.fromNodeId) as GDisplayObject;
      final to = nodesLayer.getChildByName(edge.toNodeId) as GDisplayObject;
      drawLine(from, to);
    }
  }

  void drawLine(GDisplayObject a, GDisplayObject b) {
    final edge = edgesLayer.addChild(GShape());
    edge.graphics
        .lineStyle(3, Colors.deepOrangeAccent)
        .moveTo(a.x, a.y)
        .lineTo(b.x, b.y)
        .endFill();
  }

  void _centerRoot() {
    if (stage == null || stage!.stageWidth <= 0) {
      stage!.onEnterFrame.addOnce((_) => _centerRoot());
      return;
    }

    final rootNode = tree.nodes.firstWhere(
      (n) => n.id == "root",
      orElse: () =>
          tree.nodes.isNotEmpty ? tree.nodes.first : SkillNodeModel(x: 0, y: 0),
    );

    camera.x = stage!.stageWidth / 2 - rootNode.x;
    camera.y = stage!.stageHeight / 2 - rootNode.y;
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
      initialDistance = 0;
    });
    stage!.onMouseScroll.add((e) {
      if (!enableZoom) return;
      final double delta = e.scrollDelta.y;
      final double scaleAmount = delta > 0 ? 0.9 : 1.1;
      camera.scale *= scaleAmount;
      camera.scale = (camera.scale * scaleAmount).clamp(0.1, 2.0);
    });
  }
}

class SkillNode extends GSprite {
  final String nodeId;
  final String label;
  final int level;
  final OnSkillNodeTap onNodeTap;
  late GShape bg;

  SkillNode({
    required this.nodeId,
    required this.label,
    required this.level,
    required this.onNodeTap,
  });

  @override
  void addedToStage() {
    Color ringColor;
    String levelName;
    if (level == 0) {
      levelName = "Root";
      ringColor = AppColors.rootRing;
    } else if (level == 1) {
      levelName = "Rookie";
      ringColor = AppColors.rookieRing;
    } else if (level == 2) {
      levelName = "Veteran";
      ringColor = AppColors.veteranRing;
    } else {
      levelName = "Master";
      ringColor = AppColors.masterRing;
    }
    final double ringRadius = 38;
    // Background circle
    bg = addChild(GShape());
    bg.graphics.beginFill(ringColor).drawCircle(0, 0, ringRadius).endFill();
    if (kDebugMode) {
      debugPrint("w:${stage!.stageWidth} h:${stage!.stageHeight}");
    }
    bg.graphics
        .beginFill(AppColors.appBackground)
        .drawCircle(0, -9, ringRadius - 11);

    final levelText = addChild(
      GText(
        text: levelName,
        textStyle: const TextStyle(
          fontFamily: 'Oxanium',
          color: Colors.amber,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    levelText.alignPivot();
    levelText.y = -10;

    String formatLabel(String text) {
      if (text.length <= 15) return text;

      final List<String> words = text.split(' ');
      String result = '';
      String currentLine = '';

      for (String word in words) {
        // If adding the word exceeds 9, move currentLine to result and start new
        if ((currentLine + word).length > 9) {
          if (currentLine.isNotEmpty) {
            result += '${currentLine.trim()}\n';
            currentLine = '';
          }

          // If a single word is longer than 9, force wrap it
          String tempWord = word;
          while (tempWord.length > 9) {
            result += '${tempWord.substring(0, 9)}\n';
            tempWord = tempWord.substring(9);
          }
          currentLine = '$tempWord ';
        } else {
          currentLine += '$word ';
        }
      }
      result += currentLine.trim();
      return result;
    }

    final formattedLabel = formatLabel(label);
    final nodeNameText = addChild(
      GText(
        text: formattedLabel,
        textStyle: const TextStyle(
          backgroundColor: AppColors.appBackground,
          fontFamily: 'Oxanium',
          color: Colors.amber,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    nodeNameText.alignPivot();
    nodeNameText.y = 55;

    mouseEnabled = true;

    onMouseOver.add((_) => bg.alpha = 0.7);
    onMouseOut.add((_) => bg.alpha = 1.0);

    onMouseDown.add((e) {
      onNodeTap(nodeId);
    });

    _pulse();
  }

  void _pulse() {
    bg.tween(
      duration: 1,
      scaleX: 1.15,
      scaleY: 1.15,
      ease: GEase.easeInOut,
      onComplete: () {
        bg.tween(
          duration: 1,
          scaleX: 1,
          scaleY: 1,
          ease: GEase.easeInOut,
          onComplete: _pulse,
        );
      },
    );
  }
}
