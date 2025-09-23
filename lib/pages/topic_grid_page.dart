import 'package:flutter/material.dart';
import '../models/topic_models.dart';
import '../data/topics_repository.dart';
import 'topic_detail_page.dart';

class TopicGridPage extends StatefulWidget {
  const TopicGridPage({super.key});

  @override
  State<TopicGridPage> createState() => _TopicGridPageState();
}

class _TopicGridPageState extends State<TopicGridPage> {
  List<Topic>? topics;
  String selectedLevel = 'All';
  final Set<String> completedTopics = {}; // Simulated completed topics
  final TopicsRepository _repo = TopicsRepository();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadTopics();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTopics() async {
    final topicsData = await _repo.loadIndex();
    setState(() {
      topics = topicsData;
    });
  }

  // Màu sắc cho từng cấp độ JLPT
  Color _getLevelColor(String level) {
    switch (level) {
      case 'N5':
        return const Color(0xFF22c55e); // xanh lá
      case 'N4':
        return const Color(0xFF3b82f6); // xanh dương
      case 'N3':
        return const Color(0xFFf97316); // cam
      case 'N2':
        return const Color(0xFFef4444); // đỏ
      case 'N1':
        return const Color(0xFFa855f7); // tím
      default:
        return Colors.grey;
    }
  }

  // Màu border cho từng cấp độ
  Color _getLevelBorderColor(String level) {
    switch (level) {
      case 'N5':
        return const Color(0xFF22c55e).withOpacity(0.3);
      case 'N4':
        return const Color(0xFF3b82f6).withOpacity(0.3);
      case 'N3':
        return const Color(0xFFf97316).withOpacity(0.3);
      case 'N2':
        return const Color(0xFFef4444).withOpacity(0.3);
      case 'N1':
        return const Color(0xFFa855f7).withOpacity(0.3);
      default:
        return Colors.grey.withOpacity(0.3);
    }
  }

  // Lọc chủ đề theo cấp độ và tìm kiếm
  List<Topic> get filteredTopics {
    if (topics == null) return [];
    
    var filtered = topics!;
    
    // Filter by level
    if (selectedLevel != 'All') {
      filtered = filtered.where((topic) => topic.level == selectedLevel).toList();
    }
    
    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((topic) {
        return topic.name.toLowerCase().contains(_searchQuery) ||
               topic.id.toLowerCase().contains(_searchQuery) ||
               _getTopicDescription(topic).toLowerCase().contains(_searchQuery);
      }).toList();
    }
    
    return filtered;
  }

  // Tính phần trăm hoàn thành
  double get completionPercentage {
    if (topics == null || topics!.isEmpty) return 0.0;
    return completedTopics.length / topics!.length;
  }

  // Lấy danh sách cấp độ duy nhất
  List<String> get availableLevels {
    if (topics == null) return ['All'];
    final levels = topics!.map((topic) => topic.level).toSet().toList();
    levels.sort();
    return ['All', ...levels];
  }

  // Mô tả gợi ý cho từng chủ đề
  String _getTopicDescription(Topic topic) {
    // Có thể mở rộng logic này dựa trên ID hoặc tên chủ đề
    if (topic.id.contains('greetings')) {
      return 'Mẫu câu chào hỏi cơ bản';
    } else if (topic.id.contains('family')) {
      return 'Từ vựng về thành viên trong gia đình';
    } else if (topic.id.contains('food')) {
      return 'Từ vựng về đồ ăn và thức uống';
    } else if (topic.id.contains('work')) {
      return 'Từ vựng về công việc và nghề nghiệp';
    } else if (topic.id.contains('travel')) {
      return 'Từ vựng về du lịch và giao thông';
    } else if (topic.level == 'N1') {
      return 'Chủ đề nâng cao cho trình độ N1';
    } else if (topic.level == 'N2') {
      return 'Chủ đề trung cấp cho trình độ N2';
    } else if (topic.level == 'N3') {
      return 'Chủ đề trung cấp cho trình độ N3';
    } else if (topic.level == 'N4') {
      return 'Chủ đề sơ cấp cho trình độ N4';
    } else {
      return 'Chủ đề cơ bản cho trình độ N5';
    }
  }

  Widget _buildStatItem({
    required IconData icon,
    required int count,
    required String label,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: color,
        ),
        const SizedBox(height: 2),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: color.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (topics == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header với Progress Bar
              _buildHeader(),
              const SizedBox(height: 24),
              
              // Search Bar
              _buildSearchBar(),
              const SizedBox(height: 16),
              
              // Filter Buttons
              _buildFilterButtons(),
              const SizedBox(height: 24),
              
              // Topic Grid
              Expanded(
                child: _buildTopicGrid(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Chủ đề học tiếng Nhật',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            Text(
              '${completedTopics.length}/${topics!.length} hoàn thành',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Progress Bar
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: completionPercentage,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF22c55e), Color(0xFF3b82f6)],
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            '${(completionPercentage * 100).round()}% hoàn thành',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm chủ đề...',
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF6B7280)),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Color(0xFF6B7280)),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: availableLevels.map((level) {
          final isSelected = selectedLevel == level;
          final levelColor = level == 'All' 
              ? const Color(0xFF374151) 
              : _getLevelColor(level);
              
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                level,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  selectedLevel = level;
                });
              },
              backgroundColor: Colors.white,
              selectedColor: levelColor,
              checkmarkColor: Colors.white,
              side: BorderSide(
                color: isSelected ? levelColor : const Color(0xFFD1D5DB),
                width: 1,
              ),
              elevation: isSelected ? 2 : 0,
              shadowColor: levelColor.withOpacity(0.3),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopicGrid() {
    if (filteredTopics.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: filteredTopics.length,
      itemBuilder: (context, index) {
        final topic = filteredTopics[index];
        return _buildTopicCard(topic);
      },
    );
  }

  Widget _buildTopicCard(Topic topic) {
    final isCompleted = completedTopics.contains(topic.id);
    final levelColor = _getLevelColor(topic.level);
    final borderColor = _getLevelBorderColor(topic.level);

    return GestureDetector(
      onTap: () {
        // Navigate to topic detail page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TopicDetailPage(topicId: topic.id),
          ),
        );
      },
      onLongPress: () {
        // Toggle completion status on long press
        setState(() {
          if (isCompleted) {
            completedTopics.remove(topic.id);
          } else {
            completedTopics.add(topic.id);
          }
        });
        
        // Show feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isCompleted 
                ? 'Đã bỏ đánh dấu hoàn thành ${topic.name}'
                : 'Đã đánh dấu hoàn thành ${topic.name}',
            ),
            duration: const Duration(seconds: 1),
            backgroundColor: isCompleted ? Colors.orange : Colors.green,
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted ? Colors.green : borderColor,
            width: isCompleted ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isCompleted 
                ? Colors.green.withOpacity(0.2)
                : Colors.black.withOpacity(0.05),
              blurRadius: isCompleted ? 15 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Completion Badge
            if (isCompleted)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF22c55e),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),

            // Card Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Text(
                    topic.icon,
                    style: const TextStyle(fontSize: 40),
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    topic.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Level Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: levelColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      topic.level,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Description
                  Text(
                    _getTopicDescription(topic),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  
                  // Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem(
                        icon: Icons.book,
                        count: topic.words.length,
                        label: 'từ',
                        color: levelColor,
                      ),
                      _buildStatItem(
                        icon: Icons.chat_bubble_outline,
                        count: topic.sentences.length,
                        label: 'câu',
                        color: levelColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Hover Effect Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      levelColor.withOpacity(0.1),
                      levelColor.withOpacity(0.05),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '📚',
            style: TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 16),
          Text(
            'Không có chủ đề nào',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            selectedLevel == 'All' 
                ? 'Chưa có chủ đề nào được tải' 
                : 'Không có chủ đề nào ở cấp độ $selectedLevel',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
