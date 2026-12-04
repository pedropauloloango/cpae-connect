ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS receive_acolhimento_emails BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS receive_vivencias_emails BOOLEAN NOT NULL DEFAULT false;

CREATE OR REPLACE FUNCTION public.is_super_admin(_user_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.user_roles
    WHERE user_id = _user_id
      AND role = 'super_admin'::public.app_role
  );
$$;

CREATE OR REPLACE FUNCTION public.has_role(_user_id UUID, _role public.app_role)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.user_roles
    WHERE user_id = _user_id
      AND (
        role = _role
        OR (
          _role = 'admin'::public.app_role
          AND role = 'super_admin'::public.app_role
        )
      )
  );
$$;

REVOKE EXECUTE ON FUNCTION public.is_super_admin(UUID) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.is_super_admin(UUID) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.has_role(UUID, public.app_role) TO authenticated, service_role;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.user_roles TO authenticated;

DROP POLICY IF EXISTS "user_roles_admin_all" ON public.user_roles;

DROP POLICY IF EXISTS "user_roles_admin_insert" ON public.user_roles;
CREATE POLICY "user_roles_admin_insert" ON public.user_roles
  FOR INSERT TO authenticated
  WITH CHECK (
    public.has_role(auth.uid(), 'admin')
    AND (
      role <> 'super_admin'::public.app_role
      OR public.is_super_admin(auth.uid())
    )
  );

DROP POLICY IF EXISTS "user_roles_admin_update" ON public.user_roles;
CREATE POLICY "user_roles_admin_update" ON public.user_roles
  FOR UPDATE TO authenticated
  USING (
    public.has_role(auth.uid(), 'admin')
    AND (
      NOT public.is_super_admin(user_id)
      OR public.is_super_admin(auth.uid())
    )
  )
  WITH CHECK (
    public.has_role(auth.uid(), 'admin')
    AND (
      role <> 'super_admin'::public.app_role
      OR public.is_super_admin(auth.uid())
    )
  );

DROP POLICY IF EXISTS "user_roles_admin_delete" ON public.user_roles;
CREATE POLICY "user_roles_admin_delete" ON public.user_roles
  FOR DELETE TO authenticated
  USING (
    public.has_role(auth.uid(), 'admin')
    AND (
      NOT public.is_super_admin(user_id)
      OR public.is_super_admin(auth.uid())
    )
  );

CREATE OR REPLACE FUNCTION public.protect_super_admin_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF public.is_super_admin(OLD.id) AND NOT public.is_super_admin(auth.uid()) THEN
    IF NEW.account_status IS DISTINCT FROM OLD.account_status
       AND NEW.account_status = 'rejeitado' THEN
      RAISE EXCEPTION 'Não é permitido rejeitar o Super Administrador.';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_protect_super_admin_profile ON public.profiles;
CREATE TRIGGER trg_protect_super_admin_profile
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.protect_super_admin_profile();

DO $$
DECLARE
  target_id UUID;
BEGIN
  SELECT id INTO target_id
  FROM auth.users
  WHERE lower(email) = lower('pedro.loango@hotmail.com')
  LIMIT 1;

  IF target_id IS NULL THEN
    RAISE NOTICE 'Usuário pedro.loango@hotmail.com não encontrado — role super_admin não aplicada.';
    RETURN;
  END IF;

  INSERT INTO public.profiles (id, full_name, email, account_status)
  SELECT
    target_id,
    COALESCE(u.raw_user_meta_data->>'full_name', 'PEDRO PAULO COIMBRA LOANGO'),
    u.email,
    'aprovado'
  FROM auth.users u
  WHERE u.id = target_id
  ON CONFLICT (id) DO UPDATE
  SET account_status = 'aprovado',
      email = EXCLUDED.email;

  DELETE FROM public.user_roles
  WHERE user_id = target_id
    AND role IN ('admin'::public.app_role, 'profissional'::public.app_role);

  INSERT INTO public.user_roles (user_id, role)
  VALUES (target_id, 'super_admin'::public.app_role)
  ON CONFLICT (user_id, role) DO NOTHING;
END $$;

ALTER TABLE public.vivencia_request_groups
  ADD COLUMN IF NOT EXISTS hora_inicio TIME;

ALTER TABLE public.vivencia_requests
  ADD COLUMN IF NOT EXISTS hora_inicio_palestra TIME;

DROP FUNCTION IF EXISTS public.submit_vivencia_request(JSONB);

CREATE OR REPLACE FUNCTION public.submit_vivencia_request(payload JSONB)
RETURNS TABLE (id UUID, numero TEXT, alert_emails TEXT[])
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_school_id UUID;
  v_id UUID;
  v_numero TEXT;
  v_group JSONB;
  v_idx INT := 0;
  v_temas TEXT[];
  v_has_groups BOOLEAN;
  v_palestra TEXT;
  v_alerts TEXT[];
  v_hora TEXT;
  v_hora_palestra TEXT;
BEGIN
  v_school_id := (payload->>'school_id')::UUID;
  v_palestra := NULLIF(trim(payload->>'palestra_tema'), '');
  v_hora_palestra := NULLIF(trim(payload->>'hora_inicio_palestra'), '');
  v_has_groups := jsonb_typeof(payload->'groups') = 'array'
    AND jsonb_array_length(payload->'groups') > 0;

  IF NOT EXISTS (
    SELECT 1 FROM public.schools s
    WHERE s.id = v_school_id AND s.deleted_at IS NULL AND s.status = 'ativa'
  ) THEN
    RAISE EXCEPTION 'Escola ou EMEI inválida';
  END IF;

  IF NOT v_has_groups AND v_palestra IS NULL THEN
    RAISE EXCEPTION 'Informe ao menos um grupo de vivência ou uma palestra';
  END IF;

  INSERT INTO public.vivencia_requests (
    school_id, school_nome_snapshot, tipo_escola, regiao_escola, solicitante_email,
    solicitante_nome, solicitante_cargo, solicitante_telefone, palestra_tema,
    data_preferivel_vivencia, data_preferivel_palestra, hora_inicio_palestra, status
  ) VALUES (
    v_school_id,
    NULLIF(trim(payload->>'school_nome'), ''),
    NULLIF(trim(payload->>'tipo_escola'), '')::public.school_tipo,
    NULLIF(trim(payload->>'regiao_escola'), ''),
    NULLIF(trim(payload->>'solicitante_email'), ''),
    NULLIF(trim(payload->>'solicitante_nome'), ''),
    NULLIF(trim(payload->>'solicitante_cargo'), ''),
    NULLIF(trim(payload->>'solicitante_telefone'), ''),
    v_palestra,
    NULLIF(trim(payload->>'data_preferivel_vivencia'), '')::DATE,
    NULLIF(trim(payload->>'data_preferivel_palestra'), '')::DATE,
    CASE WHEN v_hora_palestra IS NULL THEN NULL ELSE v_hora_palestra::TIME END,
    'recebida'::public.request_status
  )
  RETURNING vivencia_requests.id, vivencia_requests.numero INTO v_id, v_numero;

  IF v_has_groups THEN
    FOR v_group IN SELECT * FROM jsonb_array_elements(payload->'groups')
    LOOP
      v_temas := COALESCE(ARRAY(SELECT jsonb_array_elements_text(v_group->'temas')), ARRAY[]::TEXT[]);
      IF array_length(v_temas, 1) IS NULL OR array_length(v_temas, 1) < 1 THEN
        RAISE EXCEPTION 'Cada grupo de vivência precisa de ao menos um tema';
      END IF;

      v_hora := NULLIF(trim(v_group->>'hora_inicio'), '');

      INSERT INTO public.vivencia_request_groups (
        vivencia_request_id, aluno_serie, aluno_turma, periodo, temas, data_preferivel, hora_inicio, sort_order
      ) VALUES (
        v_id,
        NULLIF(trim(v_group->>'aluno_serie'), ''),
        NULLIF(trim(v_group->>'aluno_turma'), ''),
        NULLIF(trim(v_group->>'periodo'), ''),
        v_temas,
        NULLIF(trim(v_group->>'data_preferivel'), '')::DATE,
        CASE WHEN v_hora IS NULL THEN NULL ELSE v_hora::TIME END,
        v_idx
      );
      v_idx := v_idx + 1;
    END LOOP;
  END IF;

  INSERT INTO public.vivencia_activity_logs (vivencia_request_id, actor_label, action, details)
  VALUES (v_id, 'Formulário público', 'solicitacao_criada',
    jsonb_build_object('numero', v_numero, 'groups_count', v_idx, 'palestra_tema', v_palestra));

  SELECT COALESCE(array_agg(DISTINCT lower(trim(p.email))), ARRAY[]::TEXT[])
  INTO v_alerts
  FROM public.profiles p
  WHERE p.receive_vivencias_emails IS TRUE
    AND p.email IS NOT NULL
    AND length(trim(p.email)) > 3
    AND coalesce(p.account_status::text, 'aprovado') <> 'rejeitado';

  RETURN QUERY SELECT v_id, v_numero, v_alerts;
END;
$$;

REVOKE ALL ON FUNCTION public.submit_vivencia_request(JSONB) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.submit_vivencia_request(JSONB) TO anon, authenticated;

ALTER TABLE public.appointments ADD COLUMN IF NOT EXISTS modulo TEXT;
ALTER TABLE public.appointments DROP CONSTRAINT IF EXISTS appointments_modulo_check;
ALTER TABLE public.appointments
  ADD CONSTRAINT appointments_modulo_check
  CHECK (modulo IS NULL OR modulo IN ('acolhimento', 'vivencias'));
CREATE INDEX IF NOT EXISTS idx_appointments_modulo
  ON public.appointments (modulo) WHERE modulo IS NOT NULL;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS must_change_password BOOLEAN NOT NULL DEFAULT FALSE;