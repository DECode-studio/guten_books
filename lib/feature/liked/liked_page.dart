import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app/di.dart';
import '../../data/models/book.dart';
import '../../data/models/book_extensions.dart';
import '../../data/repository/book_repository.dart';
import '../shared/liked_bloc.dart';
import 'liked_cubit.dart';

class LikedPage extends StatelessWidget {
  const LikedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LikedBooksCubit(sl<BookRepository>()),
      child: const _LikedView(),
    );
  }
}

class _LikedView extends StatefulWidget {
  const _LikedView();

  @override
  State<_LikedView> createState() => _LikedViewState();
}

class _LikedViewState extends State<_LikedView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLiked());
  }

  void _loadLiked() {
    final ids = context.read<LikedBloc>().ids();
    context.read<LikedBooksCubit>().load(ids);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LikedBloc, LikedState>(
      listenWhen: (prev, next) {
        final prevIds = prev.map.keys.toSet();
        final nextIds = next.map.keys.toSet();
        return prevIds.length != nextIds.length ||
            !prevIds.containsAll(nextIds) ||
            !nextIds.containsAll(prevIds);
      },
      listener: (_, __) => _loadLiked(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Liked Books',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: BlocBuilder<LikedBooksCubit, LikedBooksState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.isFailure) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.message ?? 'Unable to fetch liked books',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _loadLiked,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (state.books.isEmpty) {
                  return const _EmptyLikedView();
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 24, top: 8),
                  itemCount: state.books.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, index) {
                    final book = state.books[index];
                    return BlocBuilder<LikedBloc, LikedState>(
                      buildWhen: (prev, next) => prev.map != next.map,
                      builder: (context, likedState) {
                        final isLiked = likedState.map.containsKey(book.id);
                        return _LikedBookTile(
                          book: book,
                          isLiked: isLiked,
                          onTap: () =>
                              context.push('/detail/${book.id}', extra: book),
                          onToggleLike: () => context
                              .read<LikedBloc>()
                              .add(ToggleLike(book.id, title: book.title)),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ),
        bottomNavigationBar: _BottomNav(
          currentIndex: 1,
          onTap: (index) {
            if (index == 0) context.go('/');
          },
        ),
      ),
    );
  }
}

class _LikedBookTile extends StatelessWidget {
  const _LikedBookTile({
    required this.book,
    required this.isLiked,
    required this.onTap,
    required this.onToggleLike,
  });

  final Book book;
  final bool isLiked;
  final VoidCallback onTap;
  final VoidCallback onToggleLike;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coverUrl = book.coverImage;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'cover-${book.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 96,
                    child: AspectRatio(
                      aspectRatio: 3 / 4,
                      child: coverUrl == null
                          ? _PlaceholderCover(title: book.title)
                          : CachedNetworkImage(
                              imageUrl: coverUrl,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.authorLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InfoChip(
                          icon: Icons.download_rounded,
                          label: '${book.downloadCount} downloads',
                        ),
                        if (book.languages.isNotEmpty)
                          _InfoChip(
                            icon: Icons.language_rounded,
                            label: book.languages
                                .map((e) => e.toUpperCase())
                                .join(', '),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleLike,
                icon: Icon(
                  isLiked ? Icons.favorite_rounded : Icons.favorite_outline,
                  color: isLiked ? theme.colorScheme.primary : Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.grey[700]),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderCover extends StatelessWidget {
  const _PlaceholderCover({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFEDE7F6),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: const Color(0xFF5E35B1),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}

class _EmptyLikedView extends StatelessWidget {
  const _EmptyLikedView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite_outline,
              size: 52, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'Books you like will appear here.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: Colors.grey[700]),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('Discover books'),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_outline),
          selectedIcon: Icon(Icons.favorite_rounded),
          label: 'Likes',
        ),
      ],
    );
  }
}
