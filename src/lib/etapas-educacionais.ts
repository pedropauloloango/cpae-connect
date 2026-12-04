import { alunoSerieLabels } from "@/lib/acolhimento-options";

export const ETAPAS_EDUCACIONAIS = [
  { value: "creche", label: "Ed Infantil (Creche 0 a 3 anos) – Grupo 1, 2 e 3" },
  { value: "pre_escola", label: "Ed Infantil (Pré-Escola 4 e 5 anos) – Grupo 4 e 5" },
  { value: "fundamental_1", label: "Ensino Fundamental 1 (1º ao 5º ano)" },
  { value: "fundamental_2", label: "Ensino Fundamental 2 (6º ao 9º ano)" },
  { value: "eja", label: "Educação de Jovens e Adultos - EJA" },
] as const;

export const ETAPA_NAO_CLASSIFICADA = {
  value: "nao_classificada",
  label: "Série não classificada",
} as const;

export type EtapaEducacional = (typeof ETAPAS_EDUCACIONAIS)[number]["value"] | typeof ETAPA_NAO_CLASSIFICADA.value;

const etapaLabels: Record<string, string> = Object.fromEntries(
  [...ETAPAS_EDUCACIONAIS, ETAPA_NAO_CLASSIFICADA].map((e) => [e.value, e.label]),
);

export function etapaLabel(value: string): string {
  return etapaLabels[value] ?? value;
}

function normalizar(texto: string): string {
  return texto
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .toLowerCase()
    .trim();
}

/**
 * Classifica a série informada no acolhimento (campo "13. Série") em uma etapa educacional.
 * Aceita tanto o rótulo gravado ("Grupo 1", "6º ano") quanto o valor do catálogo ("grupo_1", "6").
 */
export function classificarEtapa(serie: string | null | undefined): EtapaEducacional {
  const bruto = serie?.trim();
  if (!bruto) return ETAPA_NAO_CLASSIFICADA.value;
  const texto = normalizar(alunoSerieLabels[bruto] ?? bruto);

  if (/\beja\b|jovens e adultos|\bsegmento\b|\btermo\b|\bfase\b/.test(texto)) return "eja";

  const grupo = texto.match(/grupo\s*_?\s*(\d)/);
  if (grupo) {
    const n = Number(grupo[1]);
    if (n >= 1 && n <= 3) return "creche";
    if (n === 4 || n === 5) return "pre_escola";
  }
  if (/creche|bercario|maternal/.test(texto)) return "creche";
  if (/pre[\s-]?escola|jardim|infantil/.test(texto)) return "pre_escola";

  const ano = texto.match(/(\d{1,2})/);
  if (ano) {
    const n = Number(ano[1]);
    if (n >= 1 && n <= 5) return "fundamental_1";
    if (n >= 6 && n <= 9) return "fundamental_2";
  }
  return ETAPA_NAO_CLASSIFICADA.value;
}

/** Série da solicitação: campo `aluno_serie` ou, na falta dele, `aluno_turma_ano` sem a letra da turma. */
export function serieDaSolicitacao(r: { aluno_serie: string | null; aluno_turma_ano: string | null }): string | null {
  if (r.aluno_serie?.trim()) return r.aluno_serie;
  return r.aluno_turma_ano?.replace(/\s+[A-J]$/i, "").trim() || null;
}
