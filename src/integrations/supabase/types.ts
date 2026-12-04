export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.5"
  }
  public: {
    Tables: {
      activity_logs: {
        Row: {
          action: string
          actor_id: string | null
          actor_label: string | null
          created_at: string
          details: Json | null
          id: string
          request_id: string | null
        }
        ComputedFields: never
        Insert: {
          action: string
          actor_id?: string | null
          actor_label?: string | null
          created_at?: string
          details?: Json | null
          id?: string
          request_id?: string | null
        }
        Update: {
          action?: string
          actor_id?: string | null
          actor_label?: string | null
          created_at?: string
          details?: Json | null
          id?: string
          request_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "activity_logs_request_id_fkey"
            columns: ["request_id"]
            isOneToOne: false
            referencedRelation: "requests"
            referencedColumns: ["id"]
          },
        ]
      }
      appointments: {
        Row: {
          created_at: string
          created_by: string | null
          fim: string
          id: string
          inicio: string
          modulo: string | null
          numero: Database["public"]["Enums"]["meeting_number"] | null
          observacoes: string | null
          professional_id: string | null
          representante_cargo:
            | Database["public"]["Enums"]["school_representative_role"]
            | null
          representante_nome: string | null
          request_id: string | null
          school_id: string | null
          tipo: Database["public"]["Enums"]["meeting_type"]
          titulo: string
          updated_at: string
          vivencia_request_id: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          created_by?: string | null
          fim: string
          id?: string
          inicio: string
          modulo?: string | null
          numero?: Database["public"]["Enums"]["meeting_number"] | null
          observacoes?: string | null
          professional_id?: string | null
          representante_cargo?:
            | Database["public"]["Enums"]["school_representative_role"]
            | null
          representante_nome?: string | null
          request_id?: string | null
          school_id?: string | null
          tipo?: Database["public"]["Enums"]["meeting_type"]
          titulo: string
          updated_at?: string
          vivencia_request_id?: string | null
        }
        Update: {
          created_at?: string
          created_by?: string | null
          fim?: string
          id?: string
          inicio?: string
          modulo?: string | null
          numero?: Database["public"]["Enums"]["meeting_number"] | null
          observacoes?: string | null
          professional_id?: string | null
          representante_cargo?:
            | Database["public"]["Enums"]["school_representative_role"]
            | null
          representante_nome?: string | null
          request_id?: string | null
          school_id?: string | null
          tipo?: Database["public"]["Enums"]["meeting_type"]
          titulo?: string
          updated_at?: string
          vivencia_request_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "appointments_professional_id_fkey"
            columns: ["professional_id"]
            isOneToOne: false
            referencedRelation: "professionals"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "appointments_request_id_fkey"
            columns: ["request_id"]
            isOneToOne: false
            referencedRelation: "requests"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "appointments_school_id_fkey"
            columns: ["school_id"]
            isOneToOne: false
            referencedRelation: "schools"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "appointments_vivencia_request_id_fkey"
            columns: ["vivencia_request_id"]
            isOneToOne: false
            referencedRelation: "vivencia_requests"
            referencedColumns: ["id"]
          },
        ]
      }
      approvals: {
        Row: {
          closure_id: string | null
          comentario: string | null
          created_at: string
          decision: string
          id: string
          meeting_id: string | null
          reviewer_id: string | null
        }
        ComputedFields: never
        Insert: {
          closure_id?: string | null
          comentario?: string | null
          created_at?: string
          decision: string
          id?: string
          meeting_id?: string | null
          reviewer_id?: string | null
        }
        Update: {
          closure_id?: string | null
          comentario?: string | null
          created_at?: string
          decision?: string
          id?: string
          meeting_id?: string | null
          reviewer_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "approvals_closure_id_fkey"
            columns: ["closure_id"]
            isOneToOne: false
            referencedRelation: "case_closures"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "approvals_meeting_id_fkey"
            columns: ["meeting_id"]
            isOneToOne: false
            referencedRelation: "meetings"
            referencedColumns: ["id"]
          },
        ]
      }
      attachments: {
        Row: {
          created_at: string
          filename: string
          id: string
          meeting_id: string | null
          mime_type: string | null
          request_id: string | null
          size_bytes: number | null
          storage_path: string
          uploaded_by: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          filename: string
          id?: string
          meeting_id?: string | null
          mime_type?: string | null
          request_id?: string | null
          size_bytes?: number | null
          storage_path: string
          uploaded_by?: string | null
        }
        Update: {
          created_at?: string
          filename?: string
          id?: string
          meeting_id?: string | null
          mime_type?: string | null
          request_id?: string | null
          size_bytes?: number | null
          storage_path?: string
          uploaded_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "attachments_meeting_id_fkey"
            columns: ["meeting_id"]
            isOneToOne: false
            referencedRelation: "meetings"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "attachments_request_id_fkey"
            columns: ["request_id"]
            isOneToOne: false
            referencedRelation: "requests"
            referencedColumns: ["id"]
          },
        ]
      }
      case_closures: {
        Row: {
          classificacao_final: Database["public"]["Enums"]["complaint_type"]
          closed_by: string | null
          created_at: string
          documento_final_url: string | null
          id: string
          parecer_final: string | null
          relato_anexo_url: string | null
          relato_texto: string | null
          request_id: string
          resultado: Database["public"]["Enums"]["closure_result"]
          status: Database["public"]["Enums"]["report_status"]
          submitted_at: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          classificacao_final: Database["public"]["Enums"]["complaint_type"]
          closed_by?: string | null
          created_at?: string
          documento_final_url?: string | null
          id?: string
          parecer_final?: string | null
          relato_anexo_url?: string | null
          relato_texto?: string | null
          request_id: string
          resultado: Database["public"]["Enums"]["closure_result"]
          status?: Database["public"]["Enums"]["report_status"]
          submitted_at?: string | null
          updated_at?: string
        }
        Update: {
          classificacao_final?: Database["public"]["Enums"]["complaint_type"]
          closed_by?: string | null
          created_at?: string
          documento_final_url?: string | null
          id?: string
          parecer_final?: string | null
          relato_anexo_url?: string | null
          relato_texto?: string | null
          request_id?: string
          resultado?: Database["public"]["Enums"]["closure_result"]
          status?: Database["public"]["Enums"]["report_status"]
          submitted_at?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "case_closures_request_id_fkey"
            columns: ["request_id"]
            isOneToOne: true
            referencedRelation: "requests"
            referencedColumns: ["id"]
          },
        ]
      }
      meetings: {
        Row: {
          appointment_id: string | null
          created_at: string
          data_atendimento: string
          id: string
          numero: Database["public"]["Enums"]["meeting_number"]
          observacoes: string | null
          opcoes_encaminhamento: Database["public"]["Enums"]["meeting_referral_option"][]
          professional_id: string | null
          relato_anexo_url: string | null
          relato_texto: string | null
          request_id: string
          status: Database["public"]["Enums"]["report_status"]
          submitted_at: string | null
          tipo: Database["public"]["Enums"]["meeting_type"]
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          appointment_id?: string | null
          created_at?: string
          data_atendimento: string
          id?: string
          numero: Database["public"]["Enums"]["meeting_number"]
          observacoes?: string | null
          opcoes_encaminhamento?: Database["public"]["Enums"]["meeting_referral_option"][]
          professional_id?: string | null
          relato_anexo_url?: string | null
          relato_texto?: string | null
          request_id: string
          status?: Database["public"]["Enums"]["report_status"]
          submitted_at?: string | null
          tipo?: Database["public"]["Enums"]["meeting_type"]
          updated_at?: string
        }
        Update: {
          appointment_id?: string | null
          created_at?: string
          data_atendimento?: string
          id?: string
          numero?: Database["public"]["Enums"]["meeting_number"]
          observacoes?: string | null
          opcoes_encaminhamento?: Database["public"]["Enums"]["meeting_referral_option"][]
          professional_id?: string | null
          relato_anexo_url?: string | null
          relato_texto?: string | null
          request_id?: string
          status?: Database["public"]["Enums"]["report_status"]
          submitted_at?: string | null
          tipo?: Database["public"]["Enums"]["meeting_type"]
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "meetings_appointment_id_fkey"
            columns: ["appointment_id"]
            isOneToOne: false
            referencedRelation: "appointments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "meetings_professional_id_fkey"
            columns: ["professional_id"]
            isOneToOne: false
            referencedRelation: "professionals"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "meetings_request_id_fkey"
            columns: ["request_id"]
            isOneToOne: false
            referencedRelation: "requests"
            referencedColumns: ["id"]
          },
        ]
      }
      professionals: {
        Row: {
          atende_acolhimento: boolean
          atende_saude_mental: boolean
          atende_vivencias: boolean
          cargo: string | null
          cpf: string | null
          created_at: string
          deleted_at: string | null
          email: string | null
          especialidade: string | null
          id: string
          matricula: string | null
          nome: string
          regiao_atuacao: string | null
          status: Database["public"]["Enums"]["professional_status"]
          telefone: string | null
          updated_at: string
          user_id: string | null
        }
        ComputedFields: never
        Insert: {
          atende_acolhimento?: boolean
          atende_saude_mental?: boolean
          atende_vivencias?: boolean
          cargo?: string | null
          cpf?: string | null
          created_at?: string
          deleted_at?: string | null
          email?: string | null
          especialidade?: string | null
          id?: string
          matricula?: string | null
          nome: string
          regiao_atuacao?: string | null
          status?: Database["public"]["Enums"]["professional_status"]
          telefone?: string | null
          updated_at?: string
          user_id?: string | null
        }
        Update: {
          atende_acolhimento?: boolean
          atende_saude_mental?: boolean
          atende_vivencias?: boolean
          cargo?: string | null
          cpf?: string | null
          created_at?: string
          deleted_at?: string | null
          email?: string | null
          especialidade?: string | null
          id?: string
          matricula?: string | null
          nome?: string
          regiao_atuacao?: string | null
          status?: Database["public"]["Enums"]["professional_status"]
          telefone?: string | null
          updated_at?: string
          user_id?: string | null
        }
        Relationships: []
      }
      profiles: {
        Row: {
          account_status: Database["public"]["Enums"]["account_status"]
          avatar_url: string | null
          created_at: string
          email: string | null
          full_name: string
          id: string
          must_change_password: boolean
          phone: string | null
          receive_acolhimento_emails: boolean
          receive_vivencias_emails: boolean
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          account_status?: Database["public"]["Enums"]["account_status"]
          avatar_url?: string | null
          created_at?: string
          email?: string | null
          full_name?: string
          id: string
          must_change_password?: boolean
          phone?: string | null
          receive_acolhimento_emails?: boolean
          receive_vivencias_emails?: boolean
          updated_at?: string
        }
        Update: {
          account_status?: Database["public"]["Enums"]["account_status"]
          avatar_url?: string | null
          created_at?: string
          email?: string | null
          full_name?: string
          id?: string
          must_change_password?: boolean
          phone?: string | null
          receive_acolhimento_emails?: boolean
          receive_vivencias_emails?: boolean
          updated_at?: string
        }
        Relationships: []
      }
      requests: {
        Row: {
          acolhido_anteriormente: boolean | null
          aluno_nascimento: string | null
          aluno_nome: string
          aluno_serie: string | null
          aluno_sexo: string | null
          aluno_turma: string | null
          aluno_turma_ano: string | null
          assigned_at: string | null
          assigned_by: string | null
          assigned_professional_id: string | null
          autorizacao_ata: string | null
          comunicou_abuso: string[]
          created_at: string
          deleted_at: string | null
          descricao: string | null
          diretor_responsavel: string | null
          diretor_telefone: string | null
          educacao_especial: boolean | null
          id: string
          modalidade_acolhimento: string | null
          numero: string
          periodo: string | null
          regiao_escola: string | null
          responsavel_nome: string | null
          responsavel_telefone: string | null
          school_id: string | null
          school_nome_snapshot: string | null
          situacao_observada: string[]
          solicitante_cargo: string | null
          solicitante_email: string | null
          solicitante_nome: string | null
          solicitante_nome_cargo: string | null
          solicitante_telefone: string | null
          status: Database["public"]["Enums"]["request_status"]
          tipo_escola: Database["public"]["Enums"]["school_tipo"] | null
          tipo_queixa: Database["public"]["Enums"]["complaint_type"] | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          acolhido_anteriormente?: boolean | null
          aluno_nascimento?: string | null
          aluno_nome: string
          aluno_serie?: string | null
          aluno_sexo?: string | null
          aluno_turma?: string | null
          aluno_turma_ano?: string | null
          assigned_at?: string | null
          assigned_by?: string | null
          assigned_professional_id?: string | null
          autorizacao_ata?: string | null
          comunicou_abuso?: string[]
          created_at?: string
          deleted_at?: string | null
          descricao?: string | null
          diretor_responsavel?: string | null
          diretor_telefone?: string | null
          educacao_especial?: boolean | null
          id?: string
          modalidade_acolhimento?: string | null
          numero?: string
          periodo?: string | null
          regiao_escola?: string | null
          responsavel_nome?: string | null
          responsavel_telefone?: string | null
          school_id?: string | null
          school_nome_snapshot?: string | null
          situacao_observada?: string[]
          solicitante_cargo?: string | null
          solicitante_email?: string | null
          solicitante_nome?: string | null
          solicitante_nome_cargo?: string | null
          solicitante_telefone?: string | null
          status?: Database["public"]["Enums"]["request_status"]
          tipo_escola?: Database["public"]["Enums"]["school_tipo"] | null
          tipo_queixa?: Database["public"]["Enums"]["complaint_type"] | null
          updated_at?: string
        }
        Update: {
          acolhido_anteriormente?: boolean | null
          aluno_nascimento?: string | null
          aluno_nome?: string
          aluno_serie?: string | null
          aluno_sexo?: string | null
          aluno_turma?: string | null
          aluno_turma_ano?: string | null
          assigned_at?: string | null
          assigned_by?: string | null
          assigned_professional_id?: string | null
          autorizacao_ata?: string | null
          comunicou_abuso?: string[]
          created_at?: string
          deleted_at?: string | null
          descricao?: string | null
          diretor_responsavel?: string | null
          diretor_telefone?: string | null
          educacao_especial?: boolean | null
          id?: string
          modalidade_acolhimento?: string | null
          numero?: string
          periodo?: string | null
          regiao_escola?: string | null
          responsavel_nome?: string | null
          responsavel_telefone?: string | null
          school_id?: string | null
          school_nome_snapshot?: string | null
          situacao_observada?: string[]
          solicitante_cargo?: string | null
          solicitante_email?: string | null
          solicitante_nome?: string | null
          solicitante_nome_cargo?: string | null
          solicitante_telefone?: string | null
          status?: Database["public"]["Enums"]["request_status"]
          tipo_escola?: Database["public"]["Enums"]["school_tipo"] | null
          tipo_queixa?: Database["public"]["Enums"]["complaint_type"] | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "requests_assigned_professional_id_fkey"
            columns: ["assigned_professional_id"]
            isOneToOne: false
            referencedRelation: "professionals"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "requests_school_id_fkey"
            columns: ["school_id"]
            isOneToOne: false
            referencedRelation: "schools"
            referencedColumns: ["id"]
          },
        ]
      }
      saude_mental_encontros: {
        Row: {
          ano_curso: number
          created_at: string
          data: string
          deleted_at: string | null
          horario: string
          id: string
          lista_presenca_fechada: boolean
          local: string
          modulo_curso: string
          qr_ativo: boolean
          qr_expires_at: string | null
          qr_token: string
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          ano_curso?: number
          created_at?: string
          data: string
          deleted_at?: string | null
          horario: string
          id?: string
          lista_presenca_fechada?: boolean
          local: string
          modulo_curso: string
          qr_ativo?: boolean
          qr_expires_at?: string | null
          qr_token?: string
          status?: string
          updated_at?: string
        }
        Update: {
          ano_curso?: number
          created_at?: string
          data?: string
          deleted_at?: string | null
          horario?: string
          id?: string
          lista_presenca_fechada?: boolean
          local?: string
          modulo_curso?: string
          qr_ativo?: boolean
          qr_expires_at?: string | null
          qr_token?: string
          status?: string
          updated_at?: string
        }
        Relationships: []
      }
      saude_mental_inscricao_config: {
        Row: {
          encerramento_em: string | null
          id: number
          inscricoes_habilitadas: boolean
          mensagem_encerrada: string
          updated_at: string
          updated_by: string | null
        }
        ComputedFields: never
        Insert: {
          encerramento_em?: string | null
          id?: number
          inscricoes_habilitadas?: boolean
          mensagem_encerrada?: string
          updated_at?: string
          updated_by?: string | null
        }
        Update: {
          encerramento_em?: string | null
          id?: number
          inscricoes_habilitadas?: boolean
          mensagem_encerrada?: string
          updated_at?: string
          updated_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "saude_mental_inscricao_config_updated_by_fkey"
            columns: ["updated_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      saude_mental_inscritos: {
        Row: {
          ano_curso: number
          cpf: string | null
          created_at: string
          data_nascimento: string | null
          deleted_at: string | null
          deleted_by: string | null
          deleted_by_nome: string | null
          email: string | null
          email_formulario: string | null
          escola_texto: string | null
          funcao: string | null
          id: string
          inscrito_em: string | null
          nivel_escolaridade: string | null
          nome_completo: string
          numero: string
          origem: string
          school_id: string | null
          school_nome_snapshot: string | null
          sexo: string | null
          status: string
          telefone_whatsapp: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          ano_curso?: number
          cpf?: string | null
          created_at?: string
          data_nascimento?: string | null
          deleted_at?: string | null
          deleted_by?: string | null
          deleted_by_nome?: string | null
          email?: string | null
          email_formulario?: string | null
          escola_texto?: string | null
          funcao?: string | null
          id?: string
          inscrito_em?: string | null
          nivel_escolaridade?: string | null
          nome_completo: string
          numero?: string
          origem?: string
          school_id?: string | null
          school_nome_snapshot?: string | null
          sexo?: string | null
          status?: string
          telefone_whatsapp?: string | null
          updated_at?: string
        }
        Update: {
          ano_curso?: number
          cpf?: string | null
          created_at?: string
          data_nascimento?: string | null
          deleted_at?: string | null
          deleted_by?: string | null
          deleted_by_nome?: string | null
          email?: string | null
          email_formulario?: string | null
          escola_texto?: string | null
          funcao?: string | null
          id?: string
          inscrito_em?: string | null
          nivel_escolaridade?: string | null
          nome_completo?: string
          numero?: string
          origem?: string
          school_id?: string | null
          school_nome_snapshot?: string | null
          sexo?: string | null
          status?: string
          telefone_whatsapp?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "saude_mental_inscritos_deleted_by_fkey"
            columns: ["deleted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "saude_mental_inscritos_school_id_fkey"
            columns: ["school_id"]
            isOneToOne: false
            referencedRelation: "schools"
            referencedColumns: ["id"]
          },
        ]
      }
      saude_mental_presencas: {
        Row: {
          cpf_informado: string | null
          created_at: string
          encontro_id: string
          id: string
          inscrito_id: string
          origem: string
          registrado_em: string
          registrado_ip: string | null
        }
        ComputedFields: never
        Insert: {
          cpf_informado?: string | null
          created_at?: string
          encontro_id: string
          id?: string
          inscrito_id: string
          origem?: string
          registrado_em?: string
          registrado_ip?: string | null
        }
        Update: {
          cpf_informado?: string | null
          created_at?: string
          encontro_id?: string
          id?: string
          inscrito_id?: string
          origem?: string
          registrado_em?: string
          registrado_ip?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "saude_mental_presencas_encontro_id_fkey"
            columns: ["encontro_id"]
            isOneToOne: false
            referencedRelation: "saude_mental_encontros"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "saude_mental_presencas_inscrito_id_fkey"
            columns: ["inscrito_id"]
            isOneToOne: false
            referencedRelation: "saude_mental_inscritos"
            referencedColumns: ["id"]
          },
        ]
      }
      school_series: {
        Row: {
          created_at: string
          deleted_at: string | null
          id: string
          label: string
          sort_order: number
          updated_at: string
          value: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          deleted_at?: string | null
          id?: string
          label: string
          sort_order?: number
          updated_at?: string
          value: string
        }
        Update: {
          created_at?: string
          deleted_at?: string | null
          id?: string
          label?: string
          sort_order?: number
          updated_at?: string
          value?: string
        }
        Relationships: []
      }
      school_turmas: {
        Row: {
          created_at: string
          deleted_at: string | null
          id: string
          label: string
          sort_order: number
          updated_at: string
          value: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          deleted_at?: string | null
          id?: string
          label: string
          sort_order?: number
          updated_at?: string
          value: string
        }
        Update: {
          created_at?: string
          deleted_at?: string | null
          id?: string
          label?: string
          sort_order?: number
          updated_at?: string
          value?: string
        }
        Relationships: []
      }
      schools: {
        Row: {
          bairro: string | null
          cep: string | null
          codigo_inep: string | null
          codigo_siger: string | null
          created_at: string
          deleted_at: string | null
          diretor_adjunto_celular: string | null
          diretor_adjunto_nome: string | null
          diretor_celular: string | null
          diretor_cpf: string | null
          diretor_nome: string | null
          email: string | null
          endereco: string | null
          geocode_status: string | null
          id: string
          latitude: number | null
          longitude: number | null
          nome: string
          ramal: string | null
          regiao: string | null
          status: Database["public"]["Enums"]["school_status"]
          tipo_escola: Database["public"]["Enums"]["school_tipo"]
          tipologia: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          bairro?: string | null
          cep?: string | null
          codigo_inep?: string | null
          codigo_siger?: string | null
          created_at?: string
          deleted_at?: string | null
          diretor_adjunto_celular?: string | null
          diretor_adjunto_nome?: string | null
          diretor_celular?: string | null
          diretor_cpf?: string | null
          diretor_nome?: string | null
          email?: string | null
          endereco?: string | null
          geocode_status?: string | null
          id?: string
          latitude?: number | null
          longitude?: number | null
          nome: string
          ramal?: string | null
          regiao?: string | null
          status?: Database["public"]["Enums"]["school_status"]
          tipo_escola?: Database["public"]["Enums"]["school_tipo"]
          tipologia?: string | null
          updated_at?: string
        }
        Update: {
          bairro?: string | null
          cep?: string | null
          codigo_inep?: string | null
          codigo_siger?: string | null
          created_at?: string
          deleted_at?: string | null
          diretor_adjunto_celular?: string | null
          diretor_adjunto_nome?: string | null
          diretor_celular?: string | null
          diretor_cpf?: string | null
          diretor_nome?: string | null
          email?: string | null
          endereco?: string | null
          geocode_status?: string | null
          id?: string
          latitude?: number | null
          longitude?: number | null
          nome?: string
          ramal?: string | null
          regiao?: string | null
          status?: Database["public"]["Enums"]["school_status"]
          tipo_escola?: Database["public"]["Enums"]["school_tipo"]
          tipologia?: string | null
          updated_at?: string
        }
        Relationships: []
      }
      user_roles: {
        Row: {
          created_at: string
          id: string
          role: Database["public"]["Enums"]["app_role"]
          user_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          role: Database["public"]["Enums"]["app_role"]
          user_id: string
        }
        Update: {
          created_at?: string
          id?: string
          role?: Database["public"]["Enums"]["app_role"]
          user_id?: string
        }
        Relationships: []
      }
      vivencia_activity_logs: {
        Row: {
          action: string
          actor_id: string | null
          actor_label: string | null
          created_at: string
          details: Json | null
          id: string
          vivencia_request_id: string
        }
        ComputedFields: never
        Insert: {
          action: string
          actor_id?: string | null
          actor_label?: string | null
          created_at?: string
          details?: Json | null
          id?: string
          vivencia_request_id: string
        }
        Update: {
          action?: string
          actor_id?: string | null
          actor_label?: string | null
          created_at?: string
          details?: Json | null
          id?: string
          vivencia_request_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "vivencia_activity_logs_vivencia_request_id_fkey"
            columns: ["vivencia_request_id"]
            isOneToOne: false
            referencedRelation: "vivencia_requests"
            referencedColumns: ["id"]
          },
        ]
      }
      vivencia_reports: {
        Row: {
          ano: string | null
          coordenacao: string | null
          created_at: string
          created_by: string | null
          data_vivencia: string | null
          direcao: string | null
          id: string
          quantitativo_alunos: number | null
          relato_atendimento: string
          review_comment: string | null
          reviewed_by: string | null
          status: Database["public"]["Enums"]["report_status"]
          submitted_at: string | null
          submitted_by: string | null
          tecnicos_cpae: string | null
          tema: string | null
          turma: string | null
          turno: string | null
          unidade_escolar: string | null
          updated_at: string
          vivencia_request_id: string
        }
        ComputedFields: never
        Insert: {
          ano?: string | null
          coordenacao?: string | null
          created_at?: string
          created_by?: string | null
          data_vivencia?: string | null
          direcao?: string | null
          id?: string
          quantitativo_alunos?: number | null
          relato_atendimento?: string
          review_comment?: string | null
          reviewed_by?: string | null
          status?: Database["public"]["Enums"]["report_status"]
          submitted_at?: string | null
          submitted_by?: string | null
          tecnicos_cpae?: string | null
          tema?: string | null
          turma?: string | null
          turno?: string | null
          unidade_escolar?: string | null
          updated_at?: string
          vivencia_request_id: string
        }
        Update: {
          ano?: string | null
          coordenacao?: string | null
          created_at?: string
          created_by?: string | null
          data_vivencia?: string | null
          direcao?: string | null
          id?: string
          quantitativo_alunos?: number | null
          relato_atendimento?: string
          review_comment?: string | null
          reviewed_by?: string | null
          status?: Database["public"]["Enums"]["report_status"]
          submitted_at?: string | null
          submitted_by?: string | null
          tecnicos_cpae?: string | null
          tema?: string | null
          turma?: string | null
          turno?: string | null
          unidade_escolar?: string | null
          updated_at?: string
          vivencia_request_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "vivencia_reports_vivencia_request_id_fkey"
            columns: ["vivencia_request_id"]
            isOneToOne: true
            referencedRelation: "vivencia_requests"
            referencedColumns: ["id"]
          },
        ]
      }
      vivencia_request_assignees: {
        Row: {
          assigned_at: string
          assigned_by: string | null
          id: string
          professional_id: string
          vivencia_request_id: string
        }
        ComputedFields: never
        Insert: {
          assigned_at?: string
          assigned_by?: string | null
          id?: string
          professional_id: string
          vivencia_request_id: string
        }
        Update: {
          assigned_at?: string
          assigned_by?: string | null
          id?: string
          professional_id?: string
          vivencia_request_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "vivencia_request_assignees_professional_id_fkey"
            columns: ["professional_id"]
            isOneToOne: false
            referencedRelation: "professionals"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "vivencia_request_assignees_vivencia_request_id_fkey"
            columns: ["vivencia_request_id"]
            isOneToOne: false
            referencedRelation: "vivencia_requests"
            referencedColumns: ["id"]
          },
        ]
      }
      vivencia_request_groups: {
        Row: {
          aluno_serie: string
          aluno_turma: string
          created_at: string
          data_preferivel: string | null
          hora_inicio: string | null
          id: string
          periodo: string
          sort_order: number
          temas: string[]
          vivencia_request_id: string
        }
        ComputedFields: never
        Insert: {
          aluno_serie: string
          aluno_turma: string
          created_at?: string
          data_preferivel?: string | null
          hora_inicio?: string | null
          id?: string
          periodo: string
          sort_order?: number
          temas?: string[]
          vivencia_request_id: string
        }
        Update: {
          aluno_serie?: string
          aluno_turma?: string
          created_at?: string
          data_preferivel?: string | null
          hora_inicio?: string | null
          id?: string
          periodo?: string
          sort_order?: number
          temas?: string[]
          vivencia_request_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "vivencia_request_groups_vivencia_request_id_fkey"
            columns: ["vivencia_request_id"]
            isOneToOne: false
            referencedRelation: "vivencia_requests"
            referencedColumns: ["id"]
          },
        ]
      }
      vivencia_request_palestras: {
        Row: {
          aluno_serie: string
          aluno_turma: string
          created_at: string
          data_preferivel: string | null
          hora_inicio: string | null
          id: string
          palestra_tema: string
          periodo: string
          sort_order: number
          vivencia_request_id: string
        }
        ComputedFields: never
        Insert: {
          aluno_serie: string
          aluno_turma: string
          created_at?: string
          data_preferivel?: string | null
          hora_inicio?: string | null
          id?: string
          palestra_tema: string
          periodo: string
          sort_order?: number
          vivencia_request_id: string
        }
        Update: {
          aluno_serie?: string
          aluno_turma?: string
          created_at?: string
          data_preferivel?: string | null
          hora_inicio?: string | null
          id?: string
          palestra_tema?: string
          periodo?: string
          sort_order?: number
          vivencia_request_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "vivencia_request_palestras_vivencia_request_id_fkey"
            columns: ["vivencia_request_id"]
            isOneToOne: false
            referencedRelation: "vivencia_requests"
            referencedColumns: ["id"]
          },
        ]
      }
      vivencia_requests: {
        Row: {
          created_at: string
          data_preferivel_palestra: string | null
          data_preferivel_vivencia: string | null
          deleted_at: string | null
          hora_inicio_palestra: string | null
          id: string
          numero: string
          palestra_tema: string | null
          regiao_escola: string | null
          school_id: string | null
          school_nome_snapshot: string | null
          solicitante_cargo: string | null
          solicitante_email: string | null
          solicitante_nome: string | null
          solicitante_telefone: string | null
          status: Database["public"]["Enums"]["request_status"]
          tipo_escola: Database["public"]["Enums"]["school_tipo"] | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          data_preferivel_palestra?: string | null
          data_preferivel_vivencia?: string | null
          deleted_at?: string | null
          hora_inicio_palestra?: string | null
          id?: string
          numero?: string
          palestra_tema?: string | null
          regiao_escola?: string | null
          school_id?: string | null
          school_nome_snapshot?: string | null
          solicitante_cargo?: string | null
          solicitante_email?: string | null
          solicitante_nome?: string | null
          solicitante_telefone?: string | null
          status?: Database["public"]["Enums"]["request_status"]
          tipo_escola?: Database["public"]["Enums"]["school_tipo"] | null
          updated_at?: string
        }
        Update: {
          created_at?: string
          data_preferivel_palestra?: string | null
          data_preferivel_vivencia?: string | null
          deleted_at?: string | null
          hora_inicio_palestra?: string | null
          id?: string
          numero?: string
          palestra_tema?: string | null
          regiao_escola?: string | null
          school_id?: string | null
          school_nome_snapshot?: string | null
          solicitante_cargo?: string | null
          solicitante_email?: string | null
          solicitante_nome?: string | null
          solicitante_telefone?: string | null
          status?: Database["public"]["Enums"]["request_status"]
          tipo_escola?: Database["public"]["Enums"]["school_tipo"] | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "vivencia_requests_school_id_fkey"
            columns: ["school_id"]
            isOneToOne: false
            referencedRelation: "schools"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      _saude_mental_qr_lookup: {
        Args: { p_cpf: string; p_token: string }
        Returns: Record<string, unknown>
      }
      atualizar_presenca_ip_saude_mental: {
        Args: { p_client_ip: string; p_cpf: string; p_token: string }
        Returns: boolean
      }
      can_access_saude_mental: { Args: { _user_id: string }; Returns: boolean }
      confirmar_presenca_saude_mental: {
        Args: { p_client_ip?: string; p_cpf: string; p_token: string }
        Returns: {
          ja_registrado: boolean
          mensagem: string
          nome_completo: string
          ok: boolean
        }[]
      }
      excluir_saude_mental_inscrito: {
        Args: { p_id: string }
        Returns: undefined
      }
      get_notification_recipient_emails: {
        Args: { p_module: string }
        Returns: {
          email: string
        }[]
      }
      get_palestra_occupied_dates: {
        Args: { p_regiao: string }
        Returns: {
          data_preferivel: string
        }[]
      }
      get_palestra_school_occupied_dates: {
        Args: { p_periodo: string; p_school_id: string }
        Returns: {
          data_preferivel: string
        }[]
      }
      get_profile_names: {
        Args: { _ids: string[] }
        Returns: {
          full_name: string
          id: string
        }[]
      }
      get_saude_mental_encontro_qr: {
        Args: { p_token: string }
        Returns: {
          ano_curso: number
          data: string
          horario: string
          id: string
          local: string
          modulo_curso: string
          qr_ativo: boolean
          qr_expires_at: string
          recebimento_aberto: boolean
        }[]
      }
      get_saude_mental_inscricao_status: {
        Args: Record<PropertyKey, never>
        Returns: Json
      }
      get_vivencia_occupied_dates: {
        Args: { p_periodo: string; p_regiao: string }
        Returns: {
          data_preferivel: string
          qtd: number
        }[]
      }
      has_role: {
        Args: {
          _role: Database["public"]["Enums"]["app_role"]
          _user_id: string
        }
        Returns: boolean
      }
      is_super_admin: { Args: { _user_id: string }; Returns: boolean }
      saude_mental_inscricoes_abertas: {
        Args: Record<PropertyKey, never>
        Returns: boolean
      }
      saude_mental_inscrito_nome_usuario: {
        Args: { p_user_id: string }
        Returns: string
      }
      submit_acolhimento_request: {
        Args: { payload: Json }
        Returns: {
          alert_emails: string[]
          id: string
          numero: string
        }[]
      }
      submit_saude_mental_inscricao: {
        Args: { payload: Json }
        Returns: {
          id: string
          numero: string
        }[]
      }
      submit_vivencia_request: {
        Args: { payload: Json }
        Returns: {
          alert_emails: string[]
          id: string
          numero: string
        }[]
      }
      validar_inscrito_presenca_qr: {
        Args: { p_cpf: string; p_token: string }
        Returns: {
          ja_registrado: boolean
          mensagem: string
          nome_completo: string
          ok: boolean
        }[]
      }
    }
    Enums: {
      account_status: "pendente" | "aprovado" | "rejeitado"
      app_role: "admin" | "profissional" | "super_admin"
      closure_result:
        | "resolvido"
        | "encaminhado"
        | "em_acompanhamento"
        | "nao_localizado"
        | "concluido"
        | "concluido_com_encaminhamento"
        | "em_andamento"
      complaint_type:
        | "ansiedade_depressao"
        | "violacao_direitos"
        | "ideacao_suicida"
        | "bullying"
        | "conflito_familiar"
        | "outros"
      meeting_number: "primeiro" | "segundo" | "terceiro" | "quarto" | "quinto"
      meeting_referral_option:
        | "ubs_ubsf"
        | "clinica_escola_psicologia"
        | "caps_ij"
        | "rede_privada"
        | "dae_sugenor"
        | "conselho_tutelar"
      meeting_type:
        | "acolhimento"
        | "visita_tecnica"
        | "reuniao"
        | "outros"
        | "vivencia"
        | "palestra"
      professional_status: "ativo" | "ferias" | "licenca" | "inativo"
      report_status:
        | "rascunho"
        | "aguardando_aprovacao"
        | "aprovado"
        | "rejeitado"
        | "correcao_solicitada"
        | "registrado"
      request_status:
        | "recebida"
        | "distribuida"
        | "em_andamento"
        | "aguardando_aprovacao"
        | "concluida"
        | "cancelada"
        | "em_ajuste"
      school_representative_role:
        | "diretor"
        | "adjunto"
        | "secretario"
        | "coordenador_pedagogico"
      school_status: "ativa" | "inativa"
      school_tipo: "escola" | "emei" | "cpae" | "semed" | "outros"
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {
      account_status: ["pendente", "aprovado", "rejeitado"],
      app_role: ["admin", "profissional", "super_admin"],
      closure_result: [
        "resolvido",
        "encaminhado",
        "em_acompanhamento",
        "nao_localizado",
        "concluido",
        "concluido_com_encaminhamento",
        "em_andamento",
      ],
      complaint_type: [
        "ansiedade_depressao",
        "violacao_direitos",
        "ideacao_suicida",
        "bullying",
        "conflito_familiar",
        "outros",
      ],
      meeting_number: ["primeiro", "segundo", "terceiro", "quarto", "quinto"],
      meeting_referral_option: [
        "ubs_ubsf",
        "clinica_escola_psicologia",
        "caps_ij",
        "rede_privada",
        "dae_sugenor",
        "conselho_tutelar",
      ],
      meeting_type: [
        "acolhimento",
        "visita_tecnica",
        "reuniao",
        "outros",
        "vivencia",
        "palestra",
      ],
      professional_status: ["ativo", "ferias", "licenca", "inativo"],
      report_status: [
        "rascunho",
        "aguardando_aprovacao",
        "aprovado",
        "rejeitado",
        "correcao_solicitada",
        "registrado",
      ],
      request_status: [
        "recebida",
        "distribuida",
        "em_andamento",
        "aguardando_aprovacao",
        "concluida",
        "cancelada",
        "em_ajuste",
      ],
      school_representative_role: [
        "diretor",
        "adjunto",
        "secretario",
        "coordenador_pedagogico",
      ],
      school_status: ["ativa", "inativa"],
      school_tipo: ["escola", "emei", "cpae", "semed", "outros"],
    },
  },
} as const
