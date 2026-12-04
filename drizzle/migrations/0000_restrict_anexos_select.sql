DROP POLICY IF EXISTS anexos_auth_select ON storage.objects;
CREATE POLICY anexos_auth_select ON storage.objects FOR SELECT TO authenticated
USING (
  bucket_id = 'acolhimento-anexos' AND (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    OR owner_id = (select auth.uid()::text)
    OR EXISTS (SELECT 1 FROM public.attachments a WHERE a.storage_path = storage.objects.name)
  )
);