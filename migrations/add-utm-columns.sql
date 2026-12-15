-- ========================================
-- ADICIONAR COLUNAS DE UTM EM quiz_leads
-- Execute este SQL no Supabase SQL Editor
-- ========================================
--
-- Contexto: a tabela já tinha apenas `utm_campaign`. Os demais UTMs chegavam na
-- URL do quiz mas não eram gravados no lead. Estas colunas completam o
-- rastreamento de origem (utm_source / utm_medium / utm_content / utm_term).
--
-- Seguro de rodar mais de uma vez (IF NOT EXISTS) e não afeta leads antigos:
-- todas as colunas permitem NULL.
-- ========================================

-- 1. Colunas de origem da campanha
ALTER TABLE quiz_leads ADD COLUMN IF NOT EXISTS utm_source  TEXT;
ALTER TABLE quiz_leads ADD COLUMN IF NOT EXISTS utm_medium  TEXT;
ALTER TABLE quiz_leads ADD COLUMN IF NOT EXISTS utm_content TEXT;
ALTER TABLE quiz_leads ADD COLUMN IF NOT EXISTS utm_term    TEXT;

-- 2. Índices para segmentação por origem
CREATE INDEX IF NOT EXISTS idx_quiz_leads_utm_source ON quiz_leads(utm_source);
CREATE INDEX IF NOT EXISTS idx_quiz_leads_utm_medium ON quiz_leads(utm_medium);

-- 3. Comentários descritivos
COMMENT ON COLUMN quiz_leads.utm_source  IS 'Origem do tráfego (ex.: fb, ig, google, youtube)';
COMMENT ON COLUMN quiz_leads.utm_medium  IS 'Mídia/canal (ex.: cpc, organic, email, whatsapp)';
COMMENT ON COLUMN quiz_leads.utm_content IS 'Criativo/anúncio específico';
COMMENT ON COLUMN quiz_leads.utm_term    IS 'Palavra-chave ou público segmentado';

-- 4. Verificar estrutura final
SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'quiz_leads'
  AND column_name IN (
    'utm_campaign',
    'utm_source',
    'utm_medium',
    'utm_content',
    'utm_term'
  )
ORDER BY column_name;

-- ========================================
-- QUERIES DE EXEMPLO APÓS A MIGRAÇÃO:
-- ========================================

-- Leads por origem e mídia
-- SELECT utm_source, utm_medium, COUNT(*) AS total, AVG(lead_score) AS score_medio
-- FROM quiz_leads
-- WHERE created_at > now() - interval '30 days'
-- GROUP BY utm_source, utm_medium
-- ORDER BY total DESC;

-- Qual criativo traz os melhores leads
-- SELECT utm_campaign, utm_content, COUNT(*) AS total,
--        COUNT(*) FILTER (WHERE is_hot_lead_vip) AS vips
-- FROM quiz_leads
-- WHERE utm_content IS NOT NULL
-- GROUP BY utm_campaign, utm_content
-- ORDER BY vips DESC, total DESC;

-- Distribuição de elementos por origem
-- SELECT utm_source, elemento_principal, COUNT(*) AS total
-- FROM quiz_leads
-- GROUP BY utm_source, elemento_principal
-- ORDER BY utm_source, total DESC;
