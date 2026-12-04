-- Define em quais módulos cada profissional pode atuar.
-- Profissionais existentes permanecem disponíveis nos dois módulos.
ALTER TABLE public.professionals
  ADD COLUMN IF NOT EXISTS atende_acolhimento BOOLEAN NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS atende_vivencias BOOLEAN NOT NULL DEFAULT true;

COMMENT ON COLUMN public.professionals.atende_acolhimento IS
  'Indica se o profissional pode atender demandas do módulo Acolhimento.';

COMMENT ON COLUMN public.professionals.atende_vivencias IS
  'Indica se o profissional pode atender demandas do módulo Vivências.';

ALTER TABLE public.professionals
  DROP CONSTRAINT IF EXISTS professionals_at_least_one_module;

ALTER TABLE public.professionals
  ADD CONSTRAINT professionals_at_least_one_module
  CHECK (atende_acolhimento OR atende_vivencias);

CREATE INDEX IF NOT EXISTS idx_professionals_acolhimento
  ON public.professionals(nome)
  WHERE atende_acolhimento AND status = 'ativo' AND deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_professionals_vivencias
  ON public.professionals(nome)
  WHERE atende_vivencias AND status = 'ativo' AND deleted_at IS NULL;
-- Datas preferíveis já solicitadas por região + período (formulário público).
CREATE OR REPLACE FUNCTION public.get_vivencia_occupied_dates(
  p_regiao text,
  p_periodo text
)
RETURNS TABLE (data_preferivel date)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  WITH norm AS (
    SELECT lower(trim(both from translate(
      coalesce(p_regiao, ''),
      'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
      'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'
    ))) AS regiao_key
  )
  SELECT DISTINCT g.data_preferivel
  FROM public.vivencia_request_groups g
  JOIN public.vivencia_requests r ON r.id = g.vivencia_request_id
  LEFT JOIN public.schools s ON s.id = r.school_id
  CROSS JOIN norm
  WHERE r.deleted_at IS NULL
    AND r.status IS DISTINCT FROM 'cancelada'
    AND g.data_preferivel IS NOT NULL
    AND g.periodo = p_periodo
    AND nullif(norm.regiao_key, '') IS NOT NULL
    AND (
      lower(trim(both from translate(
        coalesce(r.regiao_escola, ''),
        'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
        'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'
      ))) = norm.regiao_key
      OR lower(trim(both from translate(
        coalesce(s.regiao, ''),
        'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
        'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'
      ))) = norm.regiao_key
    );
$$;

REVOKE ALL ON FUNCTION public.get_vivencia_occupied_dates(text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_vivencia_occupied_dates(text, text) TO anon, authenticated;
-- Datas ocupadas para palestra por região: inclui palestras e vivências já solicitadas.
CREATE OR REPLACE FUNCTION public.get_palestra_occupied_dates(p_regiao text)
RETURNS TABLE (data_preferivel date)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  WITH norm AS (
    SELECT lower(trim(both from translate(
      coalesce(p_regiao, ''),
      'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
      'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'
    ))) AS regiao_key
  ),
  same_region AS (
    SELECT r.id
    FROM public.vivencia_requests r
    LEFT JOIN public.schools s ON s.id = r.school_id
    CROSS JOIN norm
    WHERE r.deleted_at IS NULL
      AND r.status IS DISTINCT FROM 'cancelada'
      AND nullif(norm.regiao_key, '') IS NOT NULL
      AND (
        lower(trim(both from translate(
          coalesce(r.regiao_escola, ''),
          'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
          'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'
        ))) = norm.regiao_key
        OR lower(trim(both from translate(
          coalesce(s.regiao, ''),
          'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
          'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc'
        ))) = norm.regiao_key
      )
  )
  SELECT DISTINCT occupied.data_preferivel
  FROM (
    SELECT r.data_preferivel_palestra AS data_preferivel
    FROM public.vivencia_requests r
    JOIN same_region sr ON sr.id = r.id
    WHERE r.data_preferivel_palestra IS NOT NULL

    UNION

    SELECT g.data_preferivel
    FROM public.vivencia_request_groups g
    JOIN same_region sr ON sr.id = g.vivencia_request_id
    WHERE g.data_preferivel IS NOT NULL
  ) occupied;
$$;

REVOKE ALL ON FUNCTION public.get_palestra_occupied_dates(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_palestra_occupied_dates(text) TO anon, authenticated;
-- Protocolo diário / Relatório de Vivências Escolares (1 por demanda)

CREATE TABLE IF NOT EXISTS public.vivencia_reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  vivencia_request_id UUID NOT NULL UNIQUE REFERENCES public.vivencia_requests(id) ON DELETE CASCADE,
  unidade_escolar TEXT,
  ano TEXT,
  turma TEXT,
  turno TEXT,
  data_vivencia DATE,
  tema TEXT,
  quantitativo_alunos INTEGER,
  tecnicos_cpae TEXT,
  relato_atendimento TEXT NOT NULL DEFAULT '',
  direcao TEXT,
  coordenacao TEXT,
  status public.report_status NOT NULL DEFAULT 'rascunho',
  submitted_at TIMESTAMPTZ,
  submitted_by UUID REFERENCES auth.users(id),
  created_by UUID REFERENCES auth.users(id),
  reviewed_by UUID REFERENCES auth.users(id),
  review_comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_vivencia_reports_request
  ON public.vivencia_reports(vivencia_request_id);
CREATE INDEX IF NOT EXISTS idx_vivencia_reports_status
  ON public.vivencia_reports(status);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.vivencia_reports TO authenticated;
GRANT ALL ON public.vivencia_reports TO service_role;
ALTER TABLE public.vivencia_reports ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS trg_vivencia_reports_updated ON public.vivencia_reports;
CREATE TRIGGER trg_vivencia_reports_updated
  BEFORE UPDATE ON public.vivencia_reports
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP POLICY IF EXISTS "vivencia_reports_admin_all" ON public.vivencia_reports;
CREATE POLICY "vivencia_reports_admin_all" ON public.vivencia_reports FOR ALL TO authenticated
  USING (public.has_role(auth.uid(), 'admin'))
  WITH CHECK (public.has_role(auth.uid(), 'admin'));

DROP POLICY IF EXISTS "vivencia_reports_professional_select" ON public.vivencia_reports;
CREATE POLICY "vivencia_reports_professional_select" ON public.vivencia_reports FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.vivencia_request_assignees a
      JOIN public.professionals p ON p.id = a.professional_id
      WHERE a.vivencia_request_id = vivencia_reports.vivencia_request_id
        AND p.user_id = auth.uid()
        AND p.deleted_at IS NULL
    )
  );

DROP POLICY IF EXISTS "vivencia_reports_professional_insert" ON public.vivencia_reports;
CREATE POLICY "vivencia_reports_professional_insert" ON public.vivencia_reports FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.vivencia_request_assignees a
      JOIN public.professionals p ON p.id = a.professional_id
      WHERE a.vivencia_request_id = vivencia_reports.vivencia_request_id
        AND p.user_id = auth.uid()
        AND p.deleted_at IS NULL
    )
  );

DROP POLICY IF EXISTS "vivencia_reports_professional_update" ON public.vivencia_reports;
CREATE POLICY "vivencia_reports_professional_update" ON public.vivencia_reports FOR UPDATE TO authenticated
  USING (
    status IN ('rascunho', 'rejeitado', 'correcao_solicitada')
    AND EXISTS (
      SELECT 1
      FROM public.vivencia_request_assignees a
      JOIN public.professionals p ON p.id = a.professional_id
      WHERE a.vivencia_request_id = vivencia_reports.vivencia_request_id
        AND p.user_id = auth.uid()
        AND p.deleted_at IS NULL
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.vivencia_request_assignees a
      JOIN public.professionals p ON p.id = a.professional_id
      WHERE a.vivencia_request_id = vivencia_reports.vivencia_request_id
        AND p.user_id = auth.uid()
        AND p.deleted_at IS NULL
    )
  );