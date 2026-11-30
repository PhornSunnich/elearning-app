import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  static const Color _bgDark = Color(0xFF0F172A);
  static const Color _surfaceCard = Color(0xFF1E293B);
  static const Color _accentBlue = Color(0xFF2563EB);
  static const Color _mutedText = Color(0xFF94A3B8);
  static const Color _borderColor = Color(0xFF334155);

  bool _isPlaying = false;
  bool _isCompleted = false;
  double _progress = 0.35;

  final List<_LessonItem> _lessons = const [
    _LessonItem(
      id: '1',
      code: '01',
      title: 'Project Setup & Dependencies',
      duration: '10m 15s',
      isDone: true,
    ),
    _LessonItem(
      id: '2',
      code: '02',
      title: 'Controllers & Request Mapping',
      duration: '14m 20s',
      isDone: true,
    ),
    _LessonItem(
      id: '5',
      code: '05',
      title: 'Global Exception Handling',
      duration: '15m 40s',
      isDone: false,
    ),
    _LessonItem(
      id: '6',
      code: '06',
      title: 'Validation & Bean Constraints',
      duration: '12m 50s',
      isDone: false,
      isLocked: true,
    ),
  ];

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  void _toggleComplete() {
    setState(() {
      _isCompleted = !_isCompleted;
      if (_isCompleted && _progress < 1.0) {
        _progress = 1.0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeLesson = _lessons.firstWhere(
      (item) => item.id == widget.lessonId,
      orElse: () => _lessons[2],
    );

    return Scaffold(
      backgroundColor: _bgDark,
      appBar: AppBar(
        backgroundColor: _bgDark,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/explore/course/${widget.courseId}');
            }
          },
        ),
        title: Text(
          'Lesson ${activeLesson.code}: ${activeLesson.title}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Video Player Container
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF020617),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _borderColor),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: _togglePlay,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: _accentBlue.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: Column(
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6,
                            ),
                            activeTrackColor: _accentBlue,
                            inactiveTrackColor: _borderColor,
                            thumbColor: Colors.white,
                          ),
                          child: Slider(
                            value: _progress.clamp(0.0, 1.0),
                            onChanged: (value) {
                              setState(() {
                                _progress = value;
                              });
                            },
                          ),
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '05:28',
                              style: TextStyle(
                                color: _mutedText,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '15:40',
                              style: TextStyle(
                                color: _mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Lesson Title & Metadata
            Text(
              activeLesson.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Course ID: ${widget.courseId} · ${activeLesson.duration}',
              style: const TextStyle(
                color: _mutedText,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 16),

            // Previous & Complete Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      }
                    },
                    icon: const Icon(Icons.skip_previous_rounded, size: 18),
                    label: const Text('Previous'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: _borderColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleComplete,
                    icon: Icon(
                      _isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.check_rounded,
                      size: 18,
                    ),
                    label: Text(_isCompleted ? 'Completed' : 'Complete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isCompleted ? const Color(0xFF16A34A) : _accentBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Lessons List Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lessons',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${_lessons.length} items',
                  style: const TextStyle(
                    color: _mutedText,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Lessons Playlist Cards
            ..._lessons.map((item) {
              final isCurrent = item.id == widget.lessonId;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: isCurrent ? const Color(0xFF172554) : _surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCurrent ? _accentBlue : _borderColor,
                  ),
                ),
                child: ListTile(
                  enabled: !item.isLocked,
                  onTap: item.isLocked
                      ? null
                      : () {
                          context.go(
                            '/explore/course/${widget.courseId}/lesson/${item.id}',
                          );
                        },
                  leading: Icon(
                    item.isLocked
                        ? Icons.lock_outline_rounded
                        : item.isDone
                            ? Icons.check_circle_rounded
                            : Icons.play_circle_fill_rounded,
                    color: item.isLocked
                        ? _mutedText
                        : item.isDone
                            ? const Color(0xFF4ADE80)
                            : _accentBlue,
                  ),
                  title: Text(
                    '${item.code}. ${item.title}',
                    style: TextStyle(
                      color: item.isLocked ? _mutedText : Colors.white,
                      fontSize: 14,
                      fontWeight:
                          isCurrent ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    item.duration,
                    style: const TextStyle(color: _mutedText, fontSize: 12),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _LessonItem {
  const _LessonItem({
    required this.id,
    required this.code,
    required this.title,
    required this.duration,
    this.isDone = false,
    this.isLocked = false,
  });

  final String id;
  final String code;
  final String title;
  final String duration;
  final bool isDone;
  final bool isLocked;
}