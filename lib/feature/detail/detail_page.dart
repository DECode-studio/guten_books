import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app/di.dart';
import '../../data/models/book.dart';
import '../../data/models/book_extensions.dart';
import '../../data/repository/book_repository.dart';
import '../shared/liked_bloc.dart';
import 'detail_cubit.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.id,
    this.initialBook,
  });

  final int id;
  final Book? initialBook;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DetailCubit(sl<BookRepository>(), seed: initialBook)..fetch(id),
      child: _DetailView(id: id),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    final liked = context.select<LikedBloc, bool>(
      (bloc) => bloc.isLiked(id),
    );

    return BlocBuilder<DetailCubit, DetailState>(
      builder: (context, state) {
        final book = state.book;

        if (book == null && state.isLoading) {
          return const _LoadingView();
        }

        if (book == null && state.isFailure) {
          return _FailureView(
            message: state.message ?? 'Failed to load book',
            onRetry: () => context.read<DetailCubit>().fetch(id),
          );
        }

        if (book == null) {
          return const SizedBox.shrink();
        }

        final coverUrl = book.coverImage;
        final theme = Theme.of(context);

        return Scaffold(
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 360,
                    pinned: true,
                    stretch: true,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.pop(),
                    ),
                    actions: [
                      IconButton(
                        onPressed: () => context
                            .read<LikedBloc>()
                            .add(ToggleLike(book.id, title: book.title)),
                        icon: Icon(
                          liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_outline,
                          color:
                              liked ? theme.colorScheme.primary : Colors.white,
                        ),
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      stretchModes: const [
                        StretchMode.zoomBackground,
                        StretchMode.fadeTitle,
                      ],
                      background: Hero(
                        tag: 'cover-${book.id}',
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (coverUrl != null)
                              CachedNetworkImage(
                                imageUrl: coverUrl,
                                fit: BoxFit.cover,
                              )
                            else
                              _PlaceholderCover(title: book.title),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x33000000),
                                    Color(0xBB000000),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 24,
                              right: 24,
                              bottom: 32,
                              child: Text(
                                book.title,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.authorLine,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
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
                              if (book.bookshelves.isNotEmpty)
                                _InfoChip(
                                  icon: Icons.menu_book_rounded,
                                  label: book.bookshelves.first,
                                ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (book.subjects.isNotEmpty) ...[
                            Text(
                              'Subjects',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: book.subjects
                                  .map((subject) => Chip(
                                        label: Text(subject),
                                        backgroundColor: theme
                                            .colorScheme.primary
                                            .withOpacity(0.1),
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 24),
                          ],
                          Text(
                            'Available formats',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._buildFormatTiles(context, book.formats, theme),
                          const SizedBox(height: 32),
                          FilledButton.icon(
                            onPressed: () => context
                                .read<LikedBloc>()
                                .add(ToggleLike(book.id, title: book.title)),
                            icon: Icon(
                              liked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_outline,
                            ),
                            label: Text(
                              liked ? 'Remove from liked' : 'Add to liked',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (state.isLoading)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(minHeight: 2),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildFormatTiles(
    BuildContext context,
    Map<String, String> formats,
    ThemeData theme,
  ) {
    final entries = formats.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    if (entries.isEmpty) {
      return [
        Text(
          'No download links available.',
          style: theme.textTheme.bodyMedium,
        ),
      ];
    }

    return entries
        .map(
          (entry) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.insert_link_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entry.key,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
                IconButton(
                  tooltip: 'Copy download link',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: entry.value));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link copied to clipboard')),
                    );
                  },
                  icon: const Icon(Icons.content_copy_rounded),
                ),
              ],
            ),
          ),
        )
        .toList();
  }
}

class _PlaceholderCover extends StatelessWidget {
  const _PlaceholderCover({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFB39DDB),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[700]),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: Colors.grey[800]),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: Colors.grey[700]),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
