<script lang="ts">
  import FolderPicker from '#lib/components/shared-components/FolderPicker.svelte';
  import { authManager } from '#lib/managers/auth-manager.svelte.ts';
  import { createPreloadedQuery, executeMutation } from '#lib/queries/client.ts';
  import { createLibraryMutation } from '#lib/queries/library.query.ts';
  import { searchUsersAdminQuery } from '#lib/queries/user-admin.query.ts';
  import { Route } from '#lib/route.ts';
  import { Field, FormModal, HelperText, Input, Select, Switch } from '@immich/ui';
  import { mdiFolderSync } from '@mdi/js';
  import { t } from 'svelte-i18n';
  import { goto } from '$app/navigation';

  let ownerId: string = $state(authManager.user.id);
  let name = $state('');
  let importPath = $state('');
  let isLocation = $state(true);
  let locationGroup = $state('');
  const query = createPreloadedQuery(searchUsersAdminQuery);
  const users = $derived(query.data);

  const onClose = async () => {
    await goto(Route.libraries());
  };

  const onSubmit = async () => {
    const trimmedPath = importPath.trim();
    await executeMutation(
      createLibraryMutation,
      [
        {
          createLibraryDto: {
            ownerId,
            name: name.trim() || undefined,
            importPaths: trimmedPath ? [trimmedPath] : undefined,
            isLocation,
            locationGroup: locationGroup.trim() || null,
          },
        },
      ],
      { onSuccess: (library) => void goto(Route.viewLibrary(library), { replaceState: true }) },
    );
  };
</script>

<FormModal
  title={$t('create_library')}
  icon={mdiFolderSync}
  size="small"
  submitText={$t('create')}
  {onClose}
  {onSubmit}
>
  <Field label={$t('owner')}>
    <Select bind:value={ownerId} options={users.map((user) => ({ label: user.name ?? '', value: user.id }))} />
    <HelperText color="warning">{$t('admin.note_cannot_be_changed_later')}</HelperText>
  </Field>
  <Field label={$t('name')}>
    <Input bind:value={name} />
  </Field>
  <Field label={$t('import_path')}>
    <FolderPicker bind:value={importPath} placeholder="/mnt/locations/screenshots" />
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
