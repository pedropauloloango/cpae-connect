ALTER TABLE public.professionals
  ADD COLUMN IF NOT EXISTS atende_saude_mental BOOLEAN NOT NULL DEFAULT false;

CREATE OR REPLACE FUNCTION public.can_access_saude_mental(_user_id UUID)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT public.has_role(_user_id, 'admin'::public.app_role)
    OR EXISTS (
      SELECT 1 FROM public.professionals p
      WHERE p.user_id = _user_id AND p.deleted_at IS NULL
        AND p.status = 'ativo' AND p.atende_saude_mental = true
    );
$$;
REVOKE EXECUTE ON FUNCTION public.can_access_saude_mental(UUID) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.can_access_saude_mental(UUID) TO authenticated, service_role;

CREATE SEQUENCE IF NOT EXISTS public.saude_mental_inscrito_number_seq START 1;

CREATE TABLE IF NOT EXISTS public.saude_mental_inscritos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  numero TEXT NOT NULL UNIQUE DEFAULT (
    'SM-' || to_char(now(), 'YYYY') || '-' || lpad(nextval('public.saude_mental_inscrito_number_seq')::text, 6, '0')
  ),
  nome_completo TEXT NOT NULL,
  cpf TEXT,
  data_nascimento DATE,
  sexo TEXT CHECK (sexo IS NULL OR sexo IN ('masculino', 'feminino', 'outros')),
  telefone_whatsapp TEXT,
  email TEXT,
  email_formulario TEXT,
  escola_texto TEXT,
  school_id UUID REFERENCES public.schools(id),
  school_nome_snapshot TEXT,
  funcao TEXT,
  nivel_escolaridade TEXT,
  ano_curso INTEGER NOT NULL DEFAULT 2026,
  inscrito_em TIMESTAMPTZ,
  origem TEXT NOT NULL DEFAULT 'formulario' CHECK (origem IN ('formulario', 'importacao')),
  status TEXT NOT NULL DEFAULT 'inscrito' CHECK (status IN ('inscrito', 'cancelado')),
  deleted_at TIMESTAMPTZ,
  deleted_by UUID REFERENCES public.profiles(id),
  deleted_by_nome TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_saude_mental_inscritos_school ON public.saude_mental_inscritos(school_id) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_saude_mental_inscritos_created ON public.saude_mental_inscritos(created_at DESC) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_saude_mental_inscritos_nome ON public.saude_mental_inscritos(nome_completo) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_saude_mental_inscritos_ano ON public.saude_mental_inscritos(ano_curso DESC) WHERE deleted_at IS NULL;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.saude_mental_inscritos TO authenticated;
GRANT ALL ON public.saude_mental_inscritos TO service_role;
GRANT USAGE, SELECT ON SEQUENCE public.saude_mental_inscrito_number_seq TO authenticated, service_role;
ALTER TABLE public.saude_mental_inscritos ENABLE ROW LEVEL SECURITY;

CREATE POLICY saude_mental_inscritos_select ON public.saude_mental_inscritos FOR SELECT TO authenticated
  USING (deleted_at IS NULL AND public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_inscritos_insert ON public.saude_mental_inscritos FOR INSERT TO authenticated
  WITH CHECK (public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_inscritos_update ON public.saude_mental_inscritos FOR UPDATE TO authenticated
  USING (deleted_at IS NULL AND public.can_access_saude_mental(auth.uid()))
  WITH CHECK (public.can_access_saude_mental(auth.uid()));

CREATE TRIGGER trg_saude_mental_inscritos_updated BEFORE UPDATE ON public.saude_mental_inscritos
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE OR REPLACE FUNCTION public.saude_mental_inscrito_nome_usuario(p_user_id UUID)
RETURNS TEXT LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$ SELECT COALESCE(NULLIF(trim(p.full_name), ''), p.email) FROM public.profiles p WHERE p.id = p_user_id; $$;
REVOKE EXECUTE ON FUNCTION public.saude_mental_inscrito_nome_usuario(UUID) FROM public, anon;

CREATE OR REPLACE FUNCTION public.trg_saude_mental_inscritos_deleted_by()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN
    NEW.deleted_by := COALESCE(NEW.deleted_by, auth.uid());
    IF NEW.deleted_by_nome IS NULL AND NEW.deleted_by IS NOT NULL THEN
      NEW.deleted_by_nome := public.saude_mental_inscrito_nome_usuario(NEW.deleted_by);
    END IF;
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER trg_saude_mental_inscritos_deleted_by BEFORE UPDATE ON public.saude_mental_inscritos
  FOR EACH ROW EXECUTE FUNCTION public.trg_saude_mental_inscritos_deleted_by();

CREATE OR REPLACE FUNCTION public.excluir_saude_mental_inscrito(p_id UUID)
RETURNS VOID LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE v_uid UUID := auth.uid();
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Não autenticado'; END IF;
  IF NOT public.can_access_saude_mental(v_uid) THEN
    RAISE EXCEPTION 'Sem permissão para excluir inscrição';
  END IF;
  UPDATE public.saude_mental_inscritos
  SET deleted_at = now(), deleted_by = v_uid, deleted_by_nome = public.saude_mental_inscrito_nome_usuario(v_uid)
  WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN RAISE EXCEPTION 'Inscrição não encontrada ou já excluída'; END IF;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.excluir_saude_mental_inscrito(UUID) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.excluir_saude_mental_inscrito(UUID) TO authenticated;

CREATE TABLE IF NOT EXISTS public.saude_mental_encontros (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  data DATE NOT NULL,
  horario TIME NOT NULL,
  local TEXT NOT NULL,
  modulo_curso TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pendente' CHECK (status IN ('pendente', 'realizado')),
  ano_curso INTEGER NOT NULL DEFAULT 2026,
  qr_token UUID NOT NULL UNIQUE DEFAULT gen_random_uuid(),
  qr_ativo BOOLEAN NOT NULL DEFAULT false,
  qr_expires_at TIMESTAMPTZ,
  lista_presenca_fechada BOOLEAN NOT NULL DEFAULT false,
  deleted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_saude_mental_encontros_data ON public.saude_mental_encontros(data DESC, horario DESC) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_saude_mental_encontros_ano ON public.saude_mental_encontros(ano_curso) WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS public.saude_mental_presencas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  encontro_id UUID NOT NULL REFERENCES public.saude_mental_encontros(id) ON DELETE CASCADE,
  inscrito_id UUID NOT NULL REFERENCES public.saude_mental_inscritos(id),
  cpf_informado TEXT,
  origem TEXT NOT NULL DEFAULT 'manual' CHECK (origem IN ('qrcode', 'manual')),
  registrado_ip TEXT,
  registrado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (encontro_id, inscrito_id)
);
CREATE INDEX IF NOT EXISTS idx_saude_mental_presencas_encontro ON public.saude_mental_presencas(encontro_id);
CREATE INDEX IF NOT EXISTS idx_saude_mental_presencas_inscrito ON public.saude_mental_presencas(inscrito_id);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.saude_mental_encontros TO authenticated;
GRANT ALL ON public.saude_mental_encontros TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.saude_mental_presencas TO authenticated;
GRANT ALL ON public.saude_mental_presencas TO service_role;
ALTER TABLE public.saude_mental_encontros ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saude_mental_presencas ENABLE ROW LEVEL SECURITY;

CREATE POLICY saude_mental_encontros_select ON public.saude_mental_encontros FOR SELECT TO authenticated
  USING (deleted_at IS NULL AND public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_encontros_insert ON public.saude_mental_encontros FOR INSERT TO authenticated
  WITH CHECK (public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_encontros_update ON public.saude_mental_encontros FOR UPDATE TO authenticated
  USING (public.can_access_saude_mental(auth.uid())) WITH CHECK (public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_encontros_delete ON public.saude_mental_encontros FOR DELETE TO authenticated
  USING (public.can_access_saude_mental(auth.uid()));

CREATE POLICY saude_mental_presencas_select ON public.saude_mental_presencas FOR SELECT TO authenticated
  USING (public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_presencas_insert ON public.saude_mental_presencas FOR INSERT TO authenticated
  WITH CHECK (public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_presencas_update ON public.saude_mental_presencas FOR UPDATE TO authenticated
  USING (public.can_access_saude_mental(auth.uid())) WITH CHECK (public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_presencas_delete ON public.saude_mental_presencas FOR DELETE TO authenticated
  USING (public.can_access_saude_mental(auth.uid()));

CREATE TRIGGER trg_saude_mental_encontros_updated BEFORE UPDATE ON public.saude_mental_encontros
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TABLE IF NOT EXISTS public.saude_mental_inscricao_config (
  id SMALLINT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  inscricoes_habilitadas BOOLEAN NOT NULL DEFAULT true,
  encerramento_em TIMESTAMPTZ,
  mensagem_encerrada TEXT NOT NULL DEFAULT 'As inscrições para o Curso de Saúde Mental na Educação estão encerradas no momento.',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by UUID REFERENCES public.profiles(id)
);
INSERT INTO public.saude_mental_inscricao_config (id) VALUES (1) ON CONFLICT (id) DO NOTHING;
GRANT SELECT, UPDATE ON public.saude_mental_inscricao_config TO authenticated;
GRANT ALL ON public.saude_mental_inscricao_config TO service_role;
ALTER TABLE public.saude_mental_inscricao_config ENABLE ROW LEVEL SECURITY;
CREATE POLICY saude_mental_inscricao_config_select ON public.saude_mental_inscricao_config FOR SELECT TO authenticated
  USING (public.can_access_saude_mental(auth.uid()));
CREATE POLICY saude_mental_inscricao_config_update ON public.saude_mental_inscricao_config FOR UPDATE TO authenticated
  USING (public.can_access_saude_mental(auth.uid())) WITH CHECK (public.can_access_saude_mental(auth.uid()));
CREATE TRIGGER trg_saude_mental_inscricao_config_updated BEFORE UPDATE ON public.saude_mental_inscricao_config
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE OR REPLACE FUNCTION public.saude_mental_inscricoes_abertas()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT COALESCE((SELECT c.inscricoes_habilitadas AND (c.encerramento_em IS NULL OR c.encerramento_em > now())
    FROM public.saude_mental_inscricao_config c WHERE c.id = 1), true);
$$;

CREATE OR REPLACE FUNCTION public.get_saude_mental_inscricao_status()
RETURNS JSONB LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT COALESCE(
    (SELECT jsonb_build_object('aberta', public.saude_mental_inscricoes_abertas(),
      'inscricoes_habilitadas', c.inscricoes_habilitadas, 'encerramento_em', c.encerramento_em,
      'mensagem_encerrada', c.mensagem_encerrada)
     FROM public.saude_mental_inscricao_config c WHERE c.id = 1),
    jsonb_build_object('aberta', true, 'inscricoes_habilitadas', true, 'encerramento_em', NULL,
      'mensagem_encerrada', 'As inscrições para o Curso de Saúde Mental na Educação estão encerradas no momento.'));
$$;
REVOKE ALL ON FUNCTION public.saude_mental_inscricoes_abertas() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.get_saude_mental_inscricao_status() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.saude_mental_inscricoes_abertas() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_saude_mental_inscricao_status() TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.submit_saude_mental_inscricao(payload JSONB)
RETURNS TABLE (id UUID, numero TEXT)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE
  v_school_id UUID; v_id UUID; v_numero TEXT; v_nome TEXT; v_ano INTEGER; v_msg TEXT; v_sexo TEXT;
BEGIN
  IF NOT public.saude_mental_inscricoes_abertas() THEN
    SELECT COALESCE(NULLIF(trim(c.mensagem_encerrada), ''),
      'As inscrições para o Curso de Saúde Mental na Educação estão encerradas no momento.')
    INTO v_msg FROM public.saude_mental_inscricao_config c WHERE c.id = 1;
    RAISE EXCEPTION '%', COALESCE(v_msg, 'As inscrições para o Curso de Saúde Mental na Educação estão encerradas no momento.');
  END IF;

  v_nome := NULLIF(trim(payload->>'nome_completo'), '');
  IF v_nome IS NULL THEN RAISE EXCEPTION 'Informe o nome completo'; END IF;

  v_sexo := lower(NULLIF(trim(payload->>'sexo'), ''));
  IF v_sexo IS NULL OR v_sexo NOT IN ('masculino', 'feminino', 'outros') THEN
    RAISE EXCEPTION 'Selecione o sexo';
  END IF;

  v_school_id := NULLIF(trim(payload->>'school_id'), '')::UUID;
  IF v_school_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.schools s WHERE s.id = v_school_id AND s.deleted_at IS NULL AND s.status = 'ativa'
  ) THEN
    RAISE EXCEPTION 'Escola ou EMEI inválida';
  END IF;

  v_ano := COALESCE(NULLIF(trim(payload->>'ano_curso'), '')::INTEGER, EXTRACT(YEAR FROM now())::INTEGER);

  INSERT INTO public.saude_mental_inscritos (
    nome_completo, cpf, data_nascimento, sexo, telefone_whatsapp, email, email_formulario, escola_texto,
    school_id, school_nome_snapshot, funcao, nivel_escolaridade, ano_curso, inscrito_em, origem, status
  ) VALUES (
    upper(v_nome),
    NULLIF(trim(payload->>'cpf'), ''),
    NULLIF(trim(payload->>'data_nascimento'), '')::DATE,
    v_sexo,
    NULLIF(trim(payload->>'telefone_whatsapp'), ''),
    NULLIF(lower(trim(payload->>'email')), ''),
    NULLIF(lower(trim(payload->>'email_formulario')), ''),
    NULLIF(trim(payload->>'escola_texto'), ''),
    v_school_id,
    NULLIF(trim(payload->>'school_nome'), ''),
    NULLIF(trim(payload->>'funcao'), ''),
    NULLIF(trim(payload->>'nivel_escolaridade'), ''),
    v_ano,
    now(),
    'formulario',
    'inscrito'
  )
  RETURNING saude_mental_inscritos.id, saude_mental_inscritos.numero INTO v_id, v_numero;

  RETURN QUERY SELECT v_id, v_numero;
END;
$$;
REVOKE ALL ON FUNCTION public.submit_saude_mental_inscricao(JSONB) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.submit_saude_mental_inscricao(JSONB) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.get_saude_mental_encontro_qr(p_token UUID)
RETURNS TABLE (id UUID, data DATE, horario TIME, local TEXT, modulo_curso TEXT, ano_curso INTEGER,
  qr_ativo BOOLEAN, qr_expires_at TIMESTAMPTZ, recebimento_aberto BOOLEAN)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE v_id UUID; v_ativo BOOLEAN; v_expires TIMESTAMPTZ;
BEGIN
  SELECT e.id, e.qr_ativo, e.qr_expires_at INTO v_id, v_ativo, v_expires
  FROM public.saude_mental_encontros e WHERE e.qr_token = p_token AND e.deleted_at IS NULL;
  IF v_id IS NULL THEN RETURN; END IF;
  IF v_ativo AND v_expires IS NOT NULL AND v_expires <= now() THEN
    UPDATE public.saude_mental_encontros SET qr_ativo = false WHERE saude_mental_encontros.id = v_id;
    v_ativo := false;
  END IF;
  RETURN QUERY SELECT e.id, e.data, e.horario, e.local, e.modulo_curso, e.ano_curso, v_ativo, e.qr_expires_at,
    (v_ativo AND e.qr_expires_at IS NOT NULL AND e.qr_expires_at > now())
  FROM public.saude_mental_encontros e WHERE e.id = v_id;
END;
$$;
REVOKE ALL ON FUNCTION public.get_saude_mental_encontro_qr(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_saude_mental_encontro_qr(UUID) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public._saude_mental_qr_lookup(p_token UUID, p_cpf TEXT,
  OUT o_erro TEXT, OUT o_encontro_id UUID, OUT o_inscrito_id UUID, OUT o_nome TEXT, OUT o_cpf TEXT)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE v_ano INTEGER; v_ativo BOOLEAN; v_expires TIMESTAMPTZ;
BEGIN
  o_cpf := regexp_replace(COALESCE(p_cpf, ''), '[^0-9]', '', 'g');
  IF length(o_cpf) <> 11 THEN o_erro := 'Informe um CPF válido com 11 dígitos.'; RETURN; END IF;
  SELECT e.id, e.ano_curso, e.qr_ativo, e.qr_expires_at INTO o_encontro_id, v_ano, v_ativo, v_expires
  FROM public.saude_mental_encontros e WHERE e.qr_token = p_token AND e.deleted_at IS NULL;
  IF o_encontro_id IS NULL THEN o_erro := 'QR Code inválido para este encontro.'; RETURN; END IF;
  IF v_ativo AND v_expires IS NOT NULL AND v_expires <= now() THEN
    UPDATE public.saude_mental_encontros SET qr_ativo = false WHERE id = o_encontro_id;
    v_ativo := false;
  END IF;
  IF NOT v_ativo OR v_expires IS NULL OR v_expires <= now() THEN
    o_erro := 'Recebimento de presença não está liberado ou a janela expirou.'; RETURN;
  END IF;
  SELECT i.id, i.nome_completo INTO o_inscrito_id, o_nome
  FROM public.saude_mental_inscritos i
  WHERE i.deleted_at IS NULL AND i.ano_curso = v_ano
    AND regexp_replace(COALESCE(i.cpf, ''), '[^0-9]', '', 'g') = o_cpf
  ORDER BY i.created_at DESC LIMIT 1;
  IF o_inscrito_id IS NULL THEN
    o_erro := 'Este CPF não está inscrito no Curso de Saúde Mental na Educação.'; RETURN;
  END IF;
END;
$$;
REVOKE ALL ON FUNCTION public._saude_mental_qr_lookup(UUID, TEXT) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.validar_inscrito_presenca_qr(p_token UUID, p_cpf TEXT)
RETURNS TABLE (ok BOOLEAN, mensagem TEXT, nome_completo TEXT, ja_registrado BOOLEAN)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE r RECORD;
BEGIN
  SELECT * INTO r FROM public._saude_mental_qr_lookup(p_token, p_cpf);
  IF r.o_erro IS NOT NULL THEN RETURN QUERY SELECT false, r.o_erro, NULL::TEXT, false; RETURN; END IF;
  IF EXISTS (SELECT 1 FROM public.saude_mental_presencas p WHERE p.encontro_id = r.o_encontro_id AND p.inscrito_id = r.o_inscrito_id) THEN
    RETURN QUERY SELECT true, 'Presença já registrada anteriormente.'::TEXT, r.o_nome, true; RETURN;
  END IF;
  RETURN QUERY SELECT true, 'Inscrito encontrado.'::TEXT, r.o_nome, false;
END;
$$;
REVOKE ALL ON FUNCTION public.validar_inscrito_presenca_qr(UUID, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.validar_inscrito_presenca_qr(UUID, TEXT) TO anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.confirmar_presenca_saude_mental(p_token UUID, p_cpf TEXT, p_client_ip TEXT DEFAULT NULL)
RETURNS TABLE (ok BOOLEAN, mensagem TEXT, nome_completo TEXT, ja_registrado BOOLEAN)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE r RECORD; v_ip TEXT;
BEGIN
  SELECT * INTO r FROM public._saude_mental_qr_lookup(p_token, p_cpf);
  IF r.o_erro IS NOT NULL THEN RETURN QUERY SELECT false, r.o_erro, NULL::TEXT, false; RETURN; END IF;
  IF EXISTS (SELECT 1 FROM public.saude_mental_presencas p WHERE p.encontro_id = r.o_encontro_id AND p.inscrito_id = r.o_inscrito_id) THEN
    RETURN QUERY SELECT true, 'Presença já registrada anteriormente.'::TEXT, r.o_nome, true; RETURN;
  END IF;
  v_ip := left(NULLIF(trim(COALESCE(p_client_ip, '')), ''), 45);
  INSERT INTO public.saude_mental_presencas (encontro_id, inscrito_id, cpf_informado, origem, registrado_ip)
  VALUES (r.o_encontro_id, r.o_inscrito_id, r.o_cpf, 'qrcode', v_ip);
  RETURN QUERY SELECT true, 'Presença confirmada com sucesso.'::TEXT, r.o_nome, false;
END;
$$;
REVOKE ALL ON FUNCTION public.confirmar_presenca_saude_mental(UUID, TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.confirmar_presenca_saude_mental(UUID, TEXT, TEXT) TO anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.atualizar_presenca_ip_saude_mental(p_token UUID, p_cpf TEXT, p_client_ip TEXT)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE v_cpf TEXT; v_encontro_id UUID; v_ano INTEGER; v_inscrito_id UUID; v_ip TEXT; v_rows INTEGER;
BEGIN
  v_cpf := regexp_replace(COALESCE(p_cpf, ''), '[^0-9]', '', 'g');
  IF length(v_cpf) <> 11 THEN RETURN false; END IF;
  v_ip := left(NULLIF(trim(COALESCE(p_client_ip, '')), ''), 45);
  IF v_ip IS NULL THEN RETURN false; END IF;
  SELECT e.id, e.ano_curso INTO v_encontro_id, v_ano FROM public.saude_mental_encontros e
  WHERE e.qr_token = p_token AND e.deleted_at IS NULL;
  IF v_encontro_id IS NULL THEN RETURN false; END IF;
  SELECT i.id INTO v_inscrito_id FROM public.saude_mental_inscritos i
  WHERE i.deleted_at IS NULL AND i.ano_curso = v_ano
    AND regexp_replace(COALESCE(i.cpf, ''), '[^0-9]', '', 'g') = v_cpf
  ORDER BY i.created_at DESC LIMIT 1;
  IF v_inscrito_id IS NULL THEN RETURN false; END IF;
  UPDATE public.saude_mental_presencas p SET registrado_ip = v_ip
  WHERE p.encontro_id = v_encontro_id AND p.inscrito_id = v_inscrito_id
    AND (p.registrado_ip IS NULL OR btrim(p.registrado_ip) = '');
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  RETURN v_rows > 0;
END;
$$;
REVOKE ALL ON FUNCTION public.atualizar_presenca_ip_saude_mental(UUID, TEXT, TEXT) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.atualizar_presenca_ip_saude_mental(UUID, TEXT, TEXT) TO service_role;