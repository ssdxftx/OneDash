import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/dto/container/container_compose_dto.dart';
import '../../../../data/dto/container/container_item_stats_dto.dart';
import '../../../../data/dto/container/container_limit_dto.dart';
import '../../../../data/dto/container/container_option_dto.dart';
import '../../../../data/dto/container/container_status_dto.dart';
import '../../../../data/dto/container/image_dtos.dart';
import '../../../../data/dto/container/network_dtos.dart';
import '../../../../data/repositories_impl/container_repository_impl.dart';

export '../../../../data/repositories_impl/container_repository_impl.dart'
    show containerRepositoryProvider;

final containerStatusProvider = FutureProvider.autoDispose<ContainerStatusDto>((
  ref,
) async {
  final repository = await ref.watch(containerRepositoryProvider.future);
  return repository.getStatus();
}, name: 'containerStatusProvider');

final containerItemStatsProvider =
    FutureProvider.autoDispose<ContainerItemStatsDto?>((ref) async {
      final repository = await ref.watch(containerRepositoryProvider.future);
      try {
        return await repository.getItemStats();
      } catch (_) {
        return null;
      }
    }, name: 'containerItemStatsProvider');

final containerImagesProvider =
    FutureProvider.autoDispose<List<DockerImageInfo>>((ref) async {
      final repository = await ref.watch(containerRepositoryProvider.future);
      final images = <DockerImageInfo>[];
      var pageNumber = 1;
      while (true) {
        final page = await repository.searchImages(
          PageImageReq(page: pageNumber, pageSize: 100),
        );
        images.addAll(page.items);
        if (page.items.isEmpty || images.length >= page.total) break;
        pageNumber++;
      }
      return images;
    }, name: 'containerImagesProvider');

final containerReposProvider = FutureProvider.autoDispose<List<ImageRepoDto>>((
  ref,
) async {
  final repository = await ref.watch(containerRepositoryProvider.future);
  return repository.listImageRepos();
}, name: 'containerImageReposProvider');

final containerNetworksProvider = FutureProvider.autoDispose<List<NetworkDto>>((
  ref,
) async {
  final repository = await ref.watch(containerRepositoryProvider.future);
  final networks = <NetworkDto>[];
  var pageNumber = 1;
  while (true) {
    final page = await repository.searchNetworks(
      page: pageNumber,
      pageSize: 100,
    );
    networks.addAll(page.items);
    if (page.items.isEmpty || networks.length >= page.total) break;
    pageNumber++;
  }
  return networks;
}, name: 'containerNetworksProvider');

final containerComposeProvider =
    FutureProvider.autoDispose<ContainerComposeSearchDto>((ref) async {
      final repository = await ref.watch(containerRepositoryProvider.future);
      return repository.searchCompose();
    }, name: 'composeProvider');

final containerVolumesProvider =
    FutureProvider.autoDispose<List<ContainerOptionDto>>((ref) async {
      final repository = await ref.watch(containerRepositoryProvider.future);
      return repository.getVolumes();
    }, name: 'containerVolumesProvider');

final containerVolumeSearchProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, query) async {
      final repository = await ref.watch(containerRepositoryProvider.future);
      final data = await repository.searchVolumes(info: query);
      final items = data['items'] as List? ?? const [];
      return [
        for (final item in items)
          if (item is Map && (item['name']?.toString().isNotEmpty ?? false))
            item['name'].toString(),
      ];
    }, name: 'containerVolumeSearchProvider');

final containerLimitProvider = FutureProvider.autoDispose<ContainerLimitDto>((
  ref,
) async {
  final repository = await ref.watch(containerRepositoryProvider.future);
  return repository.getContainerLimit();
}, name: 'containerLimitProvider');
