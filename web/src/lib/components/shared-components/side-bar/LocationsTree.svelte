<script lang="ts">
  import { createQuery } from '#lib/queries/client.ts';
  import { getLocationsQuery } from '#lib/queries/library.query.ts';
  import { Route } from '#lib/route.ts';
  import { NavbarItem } from '@immich/ui';
  import { mdiFolderMultipleImage } from '@mdi/js';
  import { t } from 'svelte-i18n';
  import { fly } from 'svelte/transition';

  const query = createQuery(getLocationsQuery);
  const locations = $derived(query.data ?? []);

  const ungrouped = $derived(locations.filter(({ locationGroup }) => !locationGroup));
  const groups = $derived.by(() => {
    const byGroup = new Map<string, typeof locations>();
    for (const location of locations) {
      if (!location.locationGroup) {
        continue;
      }
      byGroup.set(location.locationGroup, [...(byGroup.get(location.locationGroup) ?? []), location]);
    }
    return [...byGroup.entries()].sort(([a], [b]) => a.localeCompare(b));
  });

  let expanded = $state(true);

  const linkClasses =
    'flex w-full place-items-center gap-4 rounded-e-full py-3 transition-[padding] delay-100 duration-100 hover:cursor-pointer hover:bg-subtle hover:text-immich-primary md:px-10 dark:text-immich-dark-fg dark:hover:bg-immich-dark-gray dark:hover:text-immich-dark-primary';
</script>

{#if locations.length > 0}
  <NavbarItem
    title={$t('locations')}
    href={Route.viewAlbum({ id: locations[0].albumId })}
    icon={mdiFolderMultipleImage}
    bind:expanded
  >
    {#snippet items()}
      <span in:fly={{ y: -20 }} class="hidden md:block">
        {#each ungrouped as location (location.id)}
          <a href={Route.viewAlbum({ id: location.albumId })} title={location.name} class="{linkClasses} ps-10">
            <span class="grow truncate text-sm font-medium">{location.name}</span>
          </a>
        {/each}
        {#each groups as [group, items] (group)}
          <div class="truncate py-2 ps-10 text-xs font-semibold text-gray-500 uppercase dark:text-gray-400">
            {group}
          </div>
          {#each items as location (location.id)}
            <a href={Route.viewAlbum({ id: location.albumId })} title={location.name} class="{linkClasses} ps-14">
              <span class="grow truncate text-sm font-medium">{location.name}</span>
            </a>
          {/each}
        {/each}
      </span>
    {/snippet}
  </NavbarItem>
{/if}
