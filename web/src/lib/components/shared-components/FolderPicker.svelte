<script lang="ts">
  import { createQuery } from '#lib/queries/client.ts';
  import { browseFoldersQuery } from '#lib/queries/library.query.ts';
  import { Icon, Input, Text } from '@immich/ui';
  import { mdiFolderOutline, mdiFolderUpload } from '@mdi/js';
  import { t } from 'svelte-i18n';

  type Props = {
    value: string;
    placeholder?: string;
  };

  let { value = $bindable(), placeholder }: Props = $props();

  let browsePath = $state<string>();
  const query = createQuery(() => browseFoldersQuery(browsePath));
  const listing = $derived(query.data);

  const open = (path: string) => {
    browsePath = path;
    value = path;
  };
</script>

<div class="flex flex-col gap-2">
  <Input bind:value {placeholder} />

  {#if listing}
    {#if !listing.rootExists}
      <Text size="small" color="muted">{$t('folder_browser_not_configured', { values: { path: listing.root } })}</Text>
    {:else}
      <div class="max-h-60 overflow-y-auto rounded-xl border border-gray-300 dark:border-gray-700">
        <div class="truncate border-b border-gray-300 px-3 py-2 text-xs text-gray-500 dark:border-gray-700">
          {listing.path}
        </div>
        {#if listing.parent}
          <button
            type="button"
            class="flex w-full items-center gap-2 px-3 py-2 text-start text-sm hover:bg-subtle"
            onclick={() => open(listing.parent as string)}
          >
            <Icon icon={mdiFolderUpload} size="18" />
            <span>{$t('folder_browser_up')}</span>
          </button>
        {/if}
        {#each listing.directories as directory (directory.path)}
          <button
            type="button"
            class="flex w-full items-center gap-2 px-3 py-2 text-start text-sm hover:bg-subtle"
            onclick={() => open(directory.path)}
          >
            <Icon icon={mdiFolderOutline} size="18" />
            <span class="truncate">{directory.name}</span>
          </button>
        {:else}
          <div class="px-3 py-2 text-sm text-gray-500">{$t('folder_browser_empty')}</div>
        {/each}
      </div>
    {/if}
  {/if}
</div>
