import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../../../controller/home_Controller/home_Controller.dart';
import '../../component/customWegits/conversation_tile/conversation_tile.dart';
import '../../component/customWegits/user_avatar/user_Avatar.dart';
import '../../utils/constants/app_colors/App_colors.dart';
import '../../utils/constants/app_strings/app_strings.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.chats),
        actions: [
          Obx(() => Padding(
            padding: const EdgeInsets.only(right: 16),
            child: UserAvatar(
              imageUrl: controller.currentUser.value?.avatarUrl,
              name: controller.currentUser.value?.fullName,
              size: 36,
            ),
          )),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) return _buildShimmer();

        return RefreshIndicator(
          onRefresh: controller.loadData,
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // All Users horizontal list
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Text('People',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    SizedBox(
                      height: 90,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.allUsers.length,
                        itemBuilder: (context, index) {
                          final user = controller.allUsers[index];
                          return GestureDetector(
                            onTap: () => controller.openChat(user),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Column(
                                children: [
                                  UserAvatar(
                                    imageUrl: user.avatarUrl,
                                    name: user.fullName,
                                    size: 56,
                                    showOnline: true,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    (user.fullName ?? 'User').split(' ').first,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ).animate().fadeIn(delay: (index * 80).ms).slideX(begin: 0.1);
                        },
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text('Messages',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                  ],
                ),
              ),

              // Conversations
              controller.conversations.isEmpty
                  ? SliverToBoxAdapter(
                child: Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.withOpacity(0.4)),
                      const SizedBox(height: 16),
                      const Text('No conversations yet', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              )
                  : SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final conv = controller.conversations[index];
                    return ConversationTile(
                      conversation: conv,
                      onTap: () => Get.toNamed('/chat', arguments: conv),
                    ).animate().fadeIn(delay: (index * 100).ms).slideY(begin: 0.05);
                  },
                  childCount: controller.conversations.length,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 8,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}