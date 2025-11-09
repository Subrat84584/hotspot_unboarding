import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/experience.dart';

class ExperienceCard extends StatefulWidget {
  final Experience experience;
  final VoidCallback onTap;

  const ExperienceCard({
    Key? key,
    required this.experience,
    required this.onTap,
  }) : super(key: key);

  @override
  State<ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<ExperienceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.0,
      upperBound: 0.06,
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _onTap() async {
    // small tap scale animation
    await _anim.forward();
    await _anim.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.experience;
    final matrix = e.isSelected
        ? const ColorFilter.matrix(<double>[
      1, 0, 0, 0, 0,
      0, 1, 0, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 0, 1, 0,
    ])
        : const ColorFilter.matrix(<double>[
      0.2126, 0.7152, 0.0722, 0, 0,
      0.2126, 0.7152, 0.0722, 0, 0,
      0.2126, 0.7152, 0.0722, 0, 0,
      0, 0, 0, 1, 0,
    ]);

    final scale = 1 - _anim.value;

    return GestureDetector(
      onTap: _onTap,
      child: Transform.scale(
        scale: scale,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                // Background image with filter
                Positioned.fill(
                  child: ColorFiltered(
                    colorFilter: matrix,
                    child: CachedNetworkImage(
                      imageUrl: e.imageUrl.isNotEmpty
                          ? e.imageUrl
                          : 'https://via.placeholder.com/400x300.png?text=No+Image',
                      fit: BoxFit.cover,
                      placeholder: (c, s) => Container(
                        color: Colors.grey[850],
                      ),
                      errorWidget: (c, s, ex) => Container(
                        color: Colors.grey[850],
                        child: const Center(child: Icon(Icons.image, color: Colors.white30)),
                      ),
                    ),
                  ),
                ),
                // Overlay gradient
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.45),
                          Colors.black.withOpacity(0.15),
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                ),
                // Name bottom-left
                Positioned(
                  left: 10,
                  bottom: 10,
                  right: 10,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          e.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            shadows: [Shadow(blurRadius: 4)],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (e.isSelected)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const Icon(Icons.check, size: 18, color: Colors.green),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
