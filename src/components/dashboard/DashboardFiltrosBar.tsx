import { useMemo } from "react";
import { Card, CardContent } from "@/components/ui/card";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { alunoSexoOptions } from "@/lib/acolhimento-options";
import { ETAPA_NAO_CLASSIFICADA, ETAPAS_EDUCACIONAIS } from "@/lib/etapas-educacionais";
import {
  FILTROS_DASHBOARD_PADRAO,
  opcoesDeAno,
  opcoesDeMes,
  opcoesDeRegiao,
  type DashboardFiltros,
  type FiltroOpcao,
} from "@/lib/dashboard-filtros";

export function DashboardFiltrosBar({
  filtros,
  onChange,
  registros,
  mostrarEtapa = false,
  mostrarSexo = false,
}: {
  filtros: DashboardFiltros;
  onChange: (filtros: DashboardFiltros) => void;
  registros: { mes: string; regiao: string; etapa?: string; sexo?: string }[];
  /** Exibe o filtro de etapas educacionais (apenas Acolhimento). */
  mostrarEtapa?: boolean;
  /** Exibe o filtro de sexo (apenas Acolhimento). */
  mostrarSexo?: boolean;
}) {
  const anos = useMemo(() => opcoesDeAno(registros), [registros]);
  const meses = useMemo(() => opcoesDeMes(registros, filtros.ano), [registros, filtros.ano]);
  const regioes = useMemo(() => opcoesDeRegiao(registros), [registros]);
  const etapas = useMemo(() => {
    const presentes = new Set(registros.map((r) => r.etapa));
    return [...ETAPAS_EDUCACIONAIS, ETAPA_NAO_CLASSIFICADA]
      .filter((e) => presentes.has(e.value))
      .map((e) => ({ value: e.value as string, label: e.label as string }));
  }, [registros]);
  const sexos = useMemo(() => {
    const presentes = new Set(registros.map((r) => r.sexo));
    return [
      ...alunoSexoOptions.map((o) => ({ value: o.value as string, label: o.label as string })),
      ...(presentes.has("nao_informado") ? [{ value: "nao_informado", label: "Não informado" }] : []),
    ];
  }, [registros]);
  const ativos =
    filtros.ano !== "todos" ||
    filtros.mes !== "todos" ||
    filtros.regiao !== "todas" ||
    filtros.etapa !== "todas" ||
    filtros.sexo !== "todos";

  const mudarAno = (ano: string) => {
    const mesesDoAno = opcoesDeMes(registros, ano);
    const mes = mesesDoAno.some((m) => m.value === filtros.mes) ? filtros.mes : "todos";
    onChange({ ...filtros, ano, mes });
  };

  return (
    <Card className="cpae-card mb-4 border-0 shadow-none">
      <CardContent className="flex items-end gap-3 overflow-x-auto p-4">
        <FiltroSelect
          label="Ano"
          value={filtros.ano}
          onChange={mudarAno}
          options={[{ value: "todos", label: "Todos os anos" }, ...anos]}
        />
        <FiltroSelect
          label="Mês"
          value={filtros.mes}
          onChange={(mes) => onChange({ ...filtros, mes })}
          options={[{ value: "todos", label: "Todos os meses" }, ...meses]}
        />
        <FiltroSelect
          label="Região"
          value={filtros.regiao}
          onChange={(regiao) => onChange({ ...filtros, regiao })}
          options={[{ value: "todas", label: "Todas as regiões" }, ...regioes]}
        />
        {mostrarEtapa && (
          <FiltroSelect
            label="Etapas educacionais"
            value={filtros.etapa}
            onChange={(etapa) => onChange({ ...filtros, etapa })}
            options={[{ value: "todas", label: "Todas as etapas" }, ...etapas]}
            className="min-w-56 flex-[1.6]"
          />
        )}
        {mostrarSexo && (
          <FiltroSelect
            label="Sexo"
            value={filtros.sexo}
            onChange={(sexo) => onChange({ ...filtros, sexo })}
            options={[{ value: "todos", label: "Todos" }, ...sexos]}
          />
        )}
        <Button
          type="button"
          variant="outline"
          className="shrink-0"
          disabled={!ativos}
          onClick={() => onChange(FILTROS_DASHBOARD_PADRAO)}
        >
          Limpar filtros
        </Button>
      </CardContent>
    </Card>
  );
}

function FiltroSelect({
  label,
  value,
  onChange,
  options,
  className,
}: {
  label: string;
  value: string;
  onChange: (value: string) => void;
  options: FiltroOpcao[];
  className?: string;
}) {
  return (
    <label className={cn("block min-w-36 flex-1 space-y-1.5", className)}>
      <span className="text-xs font-medium text-[#64748B]">{label}</span>
      <Select value={value} onValueChange={onChange}>
        <SelectTrigger className="bg-white">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          {options.map((item) => (
            <SelectItem key={item.value} value={item.value}>
              {item.label}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </label>
  );
}
