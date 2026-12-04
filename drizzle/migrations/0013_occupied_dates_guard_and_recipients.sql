CREATE OR REPLACE FUNCTION public.get_palestra_school_occupied_dates(p_school_id uuid, p_periodo text)
RETURNS TABLE (data_preferivel date)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT DISTINCT p.data_preferivel
  FROM public.vivencia_request_palestras p
  JOIN public.vivencia_requests r ON r.id = p.vivencia_request_id
  WHERE r.deleted_at IS NULL AND r.status IS DISTINCT FROM 'cancelada'
    AND r.school_id = p_school_id AND p.periodo = p_periodo AND p.data_preferivel IS NOT NULL;
$$;
REVOKE ALL ON FUNCTION public.get_palestra_school_occupied_dates(uuid, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_palestra_school_occupied_dates(uuid, text) TO anon, authenticated;

DROP FUNCTION IF EXISTS public.get_vivencia_occupied_dates(text, text);
CREATE OR REPLACE FUNCTION public.get_vivencia_occupied_dates(p_regiao text, p_periodo text)
RETURNS TABLE (data_preferivel date, qtd bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  WITH norm AS (
    SELECT lower(trim(both from translate(coalesce(p_regiao, ''),
      'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
      'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'))) AS regiao_key
  )
  SELECT g.data_preferivel, COUNT(*)::bigint AS qtd
  FROM public.vivencia_request_groups g
  JOIN public.vivencia_requests r ON r.id = g.vivencia_request_id
  LEFT JOIN public.schools s ON s.id = r.school_id
  CROSS JOIN norm
  WHERE r.deleted_at IS NULL AND r.status IS DISTINCT FROM 'cancelada'
    AND g.data_preferivel IS NOT NULL AND g.periodo = p_periodo
    AND nullif(norm.regiao_key, '') IS NOT NULL
    AND (
      lower(trim(both from translate(coalesce(r.regiao_escola, ''),
        'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
        'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'))) = norm.regiao_key
      OR lower(trim(both from translate(coalesce(s.regiao, ''),
        'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
        'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'))) = norm.regiao_key
    )
  GROUP BY g.data_preferivel;
$$;
REVOKE ALL ON FUNCTION public.get_vivencia_occupied_dates(text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_vivencia_occupied_dates(text, text) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.profiles_guard_sensitive_columns()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE actor UUID := auth.uid(); actor_is_admin BOOLEAN;
BEGIN
  IF actor IS NULL THEN RETURN NEW; END IF;
  SELECT EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id = actor AND ur.role::text IN ('admin', 'super_admin'))
  INTO actor_is_admin;
  IF actor_is_admin THEN RETURN NEW; END IF;
  IF TG_OP = 'INSERT' THEN
    NEW.account_status := 'pendente';
    NEW.receive_acolhimento_emails := false;
    NEW.receive_vivencias_emails := false;
    RETURN NEW;
  END IF;
  IF NEW.account_status IS DISTINCT FROM OLD.account_status THEN
    RAISE EXCEPTION 'Apenas administradores podem alterar o status da conta.' USING ERRCODE = '42501';
  END IF;
  IF NEW.receive_acolhimento_emails IS DISTINCT FROM OLD.receive_acolhimento_emails
     OR NEW.receive_vivencias_emails IS DISTINCT FROM OLD.receive_vivencias_emails THEN
    RAISE EXCEPTION 'Apenas administradores podem alterar as preferências de e-mail por módulo.' USING ERRCODE = '42501';
  END IF;
  RETURN NEW;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.profiles_guard_sensitive_columns() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS trg_profiles_guard_sensitive_columns ON public.profiles;
CREATE TRIGGER trg_profiles_guard_sensitive_columns BEFORE INSERT OR UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.profiles_guard_sensitive_columns();

CREATE OR REPLACE FUNCTION public.get_notification_recipient_emails(p_module TEXT)
RETURNS TABLE (email TEXT)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT DISTINCT lower(trim(p.email))
  FROM public.profiles p
  JOIN public.user_roles ur ON ur.user_id = p.id
  WHERE ur.role::text IN ('admin', 'super_admin')
    AND p.email IS NOT NULL AND length(trim(p.email)) > 3
    AND p.account_status <> 'rejeitado'
    AND CASE p_module
      WHEN 'acolhimento' THEN p.receive_acolhimento_emails
      WHEN 'vivencias' THEN p.receive_vivencias_emails
      ELSE false END;
$$;
REVOKE ALL ON FUNCTION public.get_notification_recipient_emails(TEXT) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_notification_recipient_emails(TEXT) TO service_role;