<script lang="ts">
  import { createPreloadedQuery, executeMutation } from '#lib/queries/client.ts';
  import { getLibraryQuery, updateLibraryMutation } from '#lib/queries/library.query.ts';
  import { Route } from '#lib/route.ts';
  import { Field, FormModal, Input, Switch } from '@immich/ui';
  import { mdiRenameOutline } from '@mdi/js';
  import { t } from 'svelte-i18n';
  import { goto } from '$app/navigation';
  import type { PageProps } from './$types';

  const { params }: PageProps = $props();

  const query = createPreloadedQuery(() => getLibraryQuery(params.id));
  const library = $derived(query.data);
  let name = $derived(library.name);
  let isLocation = $derived(library.isLocation);
  let locationGroup = $derived(library.locationGroup ?? '');

  const onClose = () => void goto(Route.viewLibrary(library));

  const onSubmit = async () => {
    await executeMutation(
      updateLibraryMutation,
      [{ id: library.id, updateLibraryDto: { name, isLocation, locationGroup: locationGroup.trim() || null } }],
      { onSuccess: onClose },
    );
  };
</script>

<FormModal icon={mdiRenameOutline} title={$t('edit')} {onSubmit} {onClose} size="small">
  <Field label={$t('name')}>
    <Input bind:value={name} />
  </Field>
  <Field label={$t('show_as_location')} description={$t('show_as_location_description')}>
    <Switch bind:checked={isLocation} />
  </Field>
  {#if isLocation}
    <Field label={$t('location_group')} description={$t('location_group_description')}>
      <Input bind:value={locationGroup} />
    </Field>
  {/if}
</FormModal>
