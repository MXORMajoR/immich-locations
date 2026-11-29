import { asMutation, queryClient } from '#lib/queries/client.ts';
import { QueryKeys } from '#lib/queries/query-keys.ts';
import { removeById, replaceById } from '#lib/utils/array-utils.ts';
import {
  browseFolders,
  createLibrary,
  deleteLibrary,
  getAllLibraries,
  getLibraryStatistics,
  getLocations,
  scanLibrary,
  updateLibrary,
  type LibraryResponseDto,
} from '@immich/sdk';
import { queryOptions } from '@tanstack/svelte-query';

const findOrFail = (libraries: LibraryResponseDto[], id: string) => {
  const library = libraries.find((library) => library.id === id);
  if (!library) {
    throw new Error(`Library ${id} not found`);
  }
  return library;
};

export const getAllLibrariesQuery = () =>
  queryOptions({
    queryKey: QueryKeys.libraries(),
    queryFn: ({ signal }) => getAllLibraries({ signal }),
  });

export const browseFoldersQuery = (path?: string) =>
  queryOptions({
    queryKey: [...QueryKeys.libraries(), 'browse', path ?? null],
    queryFn: ({ signal }) => browseFolders({ path }, { signal }),
  });

export const getLocationsQuery = () =>
  queryOptions({
    queryKey: QueryKeys.locations(),
    queryFn: ({ signal }) => getLocations({ signal }),
  });

export const getLibraryQuery = (id: string) =>
  queryOptions({
    ...getAllLibrariesQuery(),
    select: (libraries) => findOrFail(libraries, id),
  });

export const getLibraryStatisticsQuery = (id: string) =>
  queryOptions({
    queryKey: QueryKeys.libraryStatistics({ id }),
    queryFn: ({ signal }) => getLibraryStatistics({ id }, { signal }),
    refetchInterval: 30_000,
  });

export const createLibraryMutation = () =>
  asMutation(createLibrary, {
    onSuccess: () => queryClient.invalidateQueries({ queryKey: QueryKeys.libraries(), exact: true }),
    meta: { error: { toast: 'errors.unable_to_create_library' } },
  });

export const updateLibraryMutation = () =>
  asMutation(updateLibrary, {
    onSuccess: async (library) => {
      queryClient.setQueryData(getAllLibrariesQuery().queryKey, replaceById(library));
      await queryClient.invalidateQueries({ queryKey: QueryKeys.libraryStatistics({ id: library.id }) });
      await queryClient.invalidateQueries({ queryKey: QueryKeys.locations() });
      await queryClient.invalidateQueries({ queryKey: QueryKeys.albums() });
    },
    meta: { success: { toast: 'admin.library_updated' }, error: { toast: 'errors.unable_to_update_library' } },
  });

export const deleteLibraryMutation = () =>
  asMutation(deleteLibrary, {
    onSuccess: (_, [{ id }]) => {
      queryClient.setQueryData(getAllLibrariesQuery().queryKey, removeById(id));
      queryClient.removeQueries({ queryKey: QueryKeys.libraryStatistics({ id }) });
    },
    meta: { success: { toast: 'admin.library_deleted' }, error: { toast: 'errors.unable_to_remove_library' } },
  });

export const scanLibraryMutation = () =>
  asMutation(scanLibrary, {
    meta: {
      success: { toast: { color: 'info', description: 'admin.scanning_library' } },
      error: { toast: 'errors.unable_to_scan_library' },
    },
  });
