DROP POLICY IF EXISTS profiles_select_auth ON public.profiles;
CREATE POLICY profiles_select_self_or_admin ON public.profiles FOR SELECT TO authenticated
USING (auth.uid() = id OR public.has_role(auth.uid(), 'admin'::public.app_role));

DROP POLICY IF EXISTS anexos_auth_select ON storage.objects;
CREATE POLICY anexos_auth_select ON storage.objects FOR SELECT TO authenticated
USING (
  bucket_id = 'acolhimento-anexos' AND (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    OR owner_id = (SELECT auth.uid()::text)
    OR EXISTS (
      SELECT 1 FROM public.attachments a
      LEFT JOIN public.requests r ON r.id = a.request_id
      LEFT JOIN public.meetings m ON m.id = a.meeting_id
      JOIN public.professionals p ON p.id IN (r.assigned_professional_id, m.professional_id)
      WHERE a.storage_path = objects.name AND p.user_id = auth.uid()
    )
  )
);