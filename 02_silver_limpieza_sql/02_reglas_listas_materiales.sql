WITH ModelosDirectos AS (
    SELECT 
        cod_articulo,
        CASE 
            WHEN UPPER(descripcion_legacy) LIKE '%ALPH%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%ALPH%' THEN 'Alpha'
            WHEN UPPER(descripcion_legacy) LIKE '%ASTR%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%ASTR%' THEN 'Astra'
            WHEN UPPER(descripcion_legacy) LIKE '%AUR%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%AUR%' THEN 'Aura'
            WHEN UPPER(descripcion_legacy) LIKE '%BET%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%BET%' THEN 'Beta'
            WHEN UPPER(descripcion_legacy) LIKE '%DELT%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%DELT%' THEN 'Delta'
            WHEN UPPER(descripcion_legacy) LIKE '%GAMM%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%GAMM%' THEN 'Gamma'
            WHEN UPPER(descripcion_legacy) LIKE '%LUMIN%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%LUMIN%' THEN 'Lumina'
            WHEN UPPER(descripcion_legacy) LIKE '%NOV%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%NOV%' THEN 'Nova'
            WHEN UPPER(descripcion_legacy) LIKE '%OMEG%' OR UPPER(descripcion_legacy) LIKE '%OMG%' OR UPPER(descripcion_legacy) LIKE '% OM%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%OMEG%' THEN 'Omega'
            WHEN UPPER(descripcion_legacy) LIKE '%ORIO%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%ORIO%' THEN 'Orion'
            WHEN UPPER(descripcion_legacy) LIKE '%ZET%' OR UPPER(COALESCE(familia_legacy, '')) LIKE '%ZET%' THEN 'Zeta'
            WHEN UPPER(descripcion_legacy) LIKE '%BRCM%' THEN 'BRCM'
            WHEN UPPER(descripcion_legacy) LIKE '%BRCL%' THEN 'BRCL'
            WHEN UPPER(descripcion_legacy) LIKE '%EF%' THEN 'EF'
            WHEN UPPER(descripcion_legacy) LIKE '%EL%' THEN 'EL'
            ELSE ''
        END AS mod_directo
    FROM articulos_cabecera
),
ModelosResueltos AS (
    SELECT 
        m.cod_articulo,
        COALESCE(
            NULLIF(m.mod_directo, ''),
            MAX(NULLIF(mh.mod_directo, '')),
            MAX(NULLIF(mp.mod_directo, '')),
            'Omega'
        ) AS modelo_final
    FROM ModelosDirectos m
    LEFT JOIN ldm_cabecera l_padre ON m.cod_articulo = l_padre.cod_articulo_padre
    LEFT JOIN ldm_detalle_componentes d_hijo ON l_padre.id_ldm = d_hijo.id_ldm
    LEFT JOIN ModelosDirectos mh ON d_hijo.cod_articulo_hijo = mh.cod_articulo AND mh.mod_directo NOT IN ('BRCM', 'BRCL', 'EF', 'EL')
    LEFT JOIN ldm_detalle_componentes d_como_hijo ON m.cod_articulo = d_como_hijo.cod_articulo_hijo
    LEFT JOIN ldm_cabecera l_su_padre ON d_como_hijo.id_ldm = l_su_padre.id_ldm
    LEFT JOIN ModelosDirectos mp ON l_su_padre.cod_articulo_padre = mp.cod_articulo
    GROUP BY m.cod_articulo
),
BrochesPorLDMDirecta AS (
    SELECT 
        l.cod_articulo_padre AS cod_art,
        MAX(CASE 
            WHEN UPPER(h.descripcion_legacy) LIKE '%BRCM%' AND UPPER(h.descripcion_legacy) LIKE '%5%' THEN 'BRCM 5'
            WHEN UPPER(h.descripcion_legacy) LIKE '%BRCM%' AND UPPER(h.descripcion_legacy) LIKE '%7%' THEN 'BRCM 7'
            WHEN UPPER(h.descripcion_legacy) LIKE '%BRCL%' AND UPPER(h.descripcion_legacy) LIKE '%5%' THEN 'BRCL 5'
            WHEN UPPER(h.descripcion_legacy) LIKE '%BRCL%' AND UPPER(h.descripcion_legacy) LIKE '%7%' THEN 'BRCL 7'
            ELSE ''
        END) AS brc,
        MAX(CASE 
            WHEN UPPER(h.descripcion_legacy) LIKE '%EF%' AND UPPER(h.descripcion_legacy) LIKE '%2%' THEN 'EF 2.0'
            WHEN UPPER(h.descripcion_legacy) LIKE '%EF%' AND UPPER(h.descripcion_legacy) LIKE '%4%' THEN 'EF 4.0'
            WHEN UPPER(h.descripcion_legacy) LIKE '%EL%' AND UPPER(h.descripcion_legacy) LIKE '%2%' THEN 'EL 2.0'
            WHEN UPPER(h.descripcion_legacy) LIKE '%EL%' AND UPPER(h.descripcion_legacy) LIKE '%4%' THEN 'EL 4.0'
            ELSE ''
        END) AS e_broche
    FROM ldm_cabecera l
    JOIN ldm_detalle_componentes d ON l.id_ldm = d.id_ldm
    JOIN articulos_cabecera h ON d.cod_articulo_hijo = h.cod_articulo
    WHERE UPPER(TRIM(h.descripcion_legacy)) LIKE 'BRO%' 
       OR UPPER(TRIM(h.descripcion_legacy)) LIKE 'BR.%' 
       OR UPPER(TRIM(h.descripcion_legacy)) LIKE 'BR %'
       OR UPPER(TRIM(h.descripcion_legacy)) LIKE 'BR1%'
    GROUP BY l.cod_articulo_padre
),
BrochesCompletosPorArticulo AS (
    SELECT 
        c.cod_articulo,
        COALESCE(NULLIF(b1.brc, ''), NULLIF(b2.brc, ''), NULLIF(b3.brc, ''), '') AS brc_final,
        COALESCE(NULLIF(b1.e_broche, ''), NULLIF(b2.e_broche, ''), NULLIF(b3.e_broche, ''), '') AS e_final
    FROM articulos_cabecera c
    LEFT JOIN BrochesPorLDMDirecta b1 ON c.cod_articulo = b1.cod_art
    LEFT JOIN ldm_cabecera l2 ON c.cod_articulo = l2.cod_articulo_padre
    LEFT JOIN ldm_detalle_componentes d2 ON l2.id_ldm = d2.id_ldm
    LEFT JOIN BrochesPorLDMDirecta b2 ON d2.cod_articulo_hijo = b2.cod_art
    LEFT JOIN ldm_cabecera l3 ON d2.cod_articulo_hijo = l3.cod_articulo_padre
    LEFT JOIN ldm_detalle_componentes d3 ON l3.id_ldm = d3.id_ldm
    LEFT JOIN BrochesPorLDMDirecta b3 ON d3.cod_articulo_hijo = b3.cod_art
    GROUP BY c.cod_articulo
),
VariantesNormalizadas AS (
    SELECT 
        v.cod_articulo,
        v.id_detalle,
        CASE 
            WHEN UPPER(TRIM(v.valor_atributo)) LIKE 'AM%' 
              OR UPPER(TRIM(v.valor_atributo)) LIKE 'BL%' 
              OR UPPER(TRIM(v.valor_atributo)) = 'BCO' 
              OR UPPER(TRIM(v.valor_atributo)) LIKE 'R%' THEN 'Color'
            ELSE 'Longitud'
        END AS atributo_limpio,
        CASE 
            WHEN UPPER(TRIM(v.valor_atributo)) LIKE 'AM%' THEN 'Amarillo'
            WHEN UPPER(TRIM(v.valor_atributo)) LIKE 'BL%' OR UPPER(TRIM(v.valor_atributo)) = 'BCO' THEN 'Blanco'
            WHEN UPPER(TRIM(v.valor_atributo)) LIKE 'R%' THEN 'Rojo'
            WHEN CAST(REPLACE(TRIM(REPLACE(REPLACE(UPPER(v.valor_atributo), 'PULG', ''), '"', '')), ',', '.') AS REAL) = 7.0 THEN '7.00'
            WHEN CAST(REPLACE(TRIM(REPLACE(REPLACE(UPPER(v.valor_atributo), 'PULG', ''), '"', '')), ',', '.') AS REAL) = 8.0 THEN '8.00'
            WHEN CAST(REPLACE(TRIM(REPLACE(REPLACE(UPPER(v.valor_atributo), 'PULG', ''), '"', '')), ',', '.') AS REAL) = 9.0 THEN '9.00'
            ELSE CAST(CAST(REPLACE(TRIM(REPLACE(REPLACE(UPPER(v.valor_atributo), 'PULG', ''), '"', '')), ',', '.') AS INTEGER) AS TEXT)
        END AS valor_limpio
    FROM articulos_variantes_atributos v
    WHERE v.valor_atributo IS NOT NULL AND TRIM(v.valor_atributo) <> ''
),
BaseNormalizada AS (
    SELECT 
        c.cod_articulo,
        c.descripcion_legacy,
        c.familia_legacy,
        vn.atributo_limpio,
        vn.valor_limpio,
        UPPER(TRIM(c.descripcion_legacy)) AS desc_up,
        UPPER(TRIM(COALESCE(c.familia_legacy, ''))) AS fam_up,
        mr.modelo_final AS modelo_limpio,
        COALESCE(bc.brc_final, '') AS brc_ldm,
        COALESCE(bc.e_final, '') AS e_ldm,
        ROW_NUMBER() OVER (
            PARTITION BY c.cod_articulo 
            ORDER BY 
                CASE WHEN vn.atributo_limpio = 'Color' THEN 1 ELSE 2 END ASC,
                CAST(vn.valor_limpio AS REAL) ASC,
                vn.id_detalle ASC
        ) AS fila_num
    FROM articulos_cabecera c
    LEFT JOIN VariantesNormalizadas vn ON c.cod_articulo = vn.cod_articulo
    LEFT JOIN ModelosResueltos mr ON c.cod_articulo = mr.cod_articulo
    LEFT JOIN BrochesCompletosPorArticulo bc ON c.cod_articulo = bc.cod_articulo
),
LimpiezaTokens AS (
    SELECT 
        *,
        CASE 
            WHEN desc_up LIKE 'BRO%' OR desc_up LIKE 'BR.%' OR desc_up LIKE 'BR %' OR desc_up LIKE 'BR10%' OR desc_up LIKE 'BR14%' OR desc_up LIKE 'BR18%' THEN 'Broche'
            WHEN desc_up LIKE 'CAD%' OR desc_up LIKE 'CDN%' OR desc_up LIKE 'C.%' OR desc_up LIKE 'C10%' OR desc_up LIKE 'C14%' OR desc_up LIKE 'C18%' THEN 'Cadena'
            WHEN desc_up LIKE 'PUL%' OR desc_up LIKE 'P.%' OR desc_up LIKE 'P10%' OR desc_up LIKE 'P14%' OR desc_up LIKE 'P18%' THEN 'Pulsera'
            WHEN desc_up LIKE 'COL%' OR desc_up LIKE 'CLL%' THEN 'Collar'
            WHEN desc_up LIKE 'RES%' OR desc_up LIKE 'RSD%' THEN 'Residuo'
            WHEN fam_up LIKE '%BROCH%' OR fam_up IN ('BRCL', 'BRCM', 'EF', 'EL') THEN 'Broche'
            WHEN fam_up LIKE '%PULS%' THEN 'Pulsera'
            WHEN fam_up LIKE '%COLL%' THEN 'Collar'
            ELSE 'Cadena'
        END AS prod_limpio,

        CASE 
            WHEN desc_up LIKE '%10%' THEN '10 K.'
            WHEN desc_up LIKE '%14%' THEN '14 K.'
            WHEN desc_up LIKE '%18%' THEN '18 K.'
            ELSE '10 K.'
        END AS kilate_limpio,

        CASE 
            WHEN desc_up LIKE '%2.00MM%' OR desc_up LIKE '%2.0MM%' THEN '2.00mm'
            WHEN desc_up LIKE '%4.00MM%' OR desc_up LIKE '%4.0MM%' THEN '4.00mm'
            WHEN desc_up LIKE '%5.00MM%' OR desc_up LIKE '%5.0MM%' THEN '5.00mm'
            WHEN desc_up LIKE '%7.00MM%' OR desc_up LIKE '%7.0MM%' THEN '7.00mm'
            WHEN desc_up LIKE '%020%' THEN '020'
            WHEN desc_up LIKE '%040%' THEN '040'
            WHEN desc_up LIKE '%060%' THEN '060'
            WHEN desc_up LIKE '%080%' THEN '080'
            ELSE ''
        END AS medida_limpia,

        CASE 
            WHEN desc_up LIKE '%IMP%' OR fam_up LIKE '%IMP%' THEN 'Imp.'
            ELSE ''
        END AS imp_limpio,

        CASE 
            WHEN desc_up LIKE '%TALL%' OR desc_up LIKE '%T/B%' OR desc_up LIKE '%T-B%' OR desc_up LIKE '%T B%' OR desc_up LIKE '% TB%' THEN 'T/B'
            ELSE ''
        END AS proc_tb,

        CASE 
            WHEN brc_ldm <> '' THEN brc_ldm
            WHEN desc_up LIKE '%BRCM 5%' OR desc_up LIKE '%BRCM5%' THEN 'BRCM 5'
            WHEN desc_up LIKE '%BRCM 7%' OR desc_up LIKE '%BRCM7%' THEN 'BRCM 7'
            WHEN desc_up LIKE '%BRCL 5%' OR desc_up LIKE '%BRCL5%' THEN 'BRCL 5'
            WHEN desc_up LIKE '%BRCL 7%' OR desc_up LIKE '%BRCL7%' THEN 'BRCL 7'
            ELSE ''
        END AS ensamble_brc,

        CASE 
            WHEN e_ldm <> '' THEN e_ldm
            WHEN desc_up LIKE '%EF 2.0%' OR desc_up LIKE '%EF2.0%' THEN 'EF 2.0'
            WHEN desc_up LIKE '%EF 4.0%' OR desc_up LIKE '%EF4.0%' THEN 'EF 4.0'
            WHEN desc_up LIKE '%EL 2.0%' OR desc_up LIKE '%EL2.0%' THEN 'EL 2.0'
            WHEN desc_up LIKE '%EL 4.0%' OR desc_up LIKE '%EL4.0%' THEN 'EL 4.0'
            ELSE ''
        END AS ensamble_e,

        CASE 
            WHEN desc_up LIKE '%REF%' OR desc_up LIKE '%R/Q%' OR desc_up LIKE '%R-Q%' OR desc_up LIKE '%R Q%' OR desc_up LIKE '% RQ%' THEN 'R/Q'
            ELSE ''
        END AS proc_rq,

        CASE 
            WHEN desc_up LIKE '%LUST%' OR desc_up LIKE '% L' THEN 'L'
            ELSE ''
        END AS proc_l
    FROM BaseNormalizada
),
EnsambladoFinal AS (
    SELECT 
        cod_articulo,
        fila_num,
        prod_limpio,
        kilate_limpio,
        atributo_limpio,
        valor_limpio,
        TRIM(REPLACE(REPLACE(REPLACE(
            prod_limpio || ' ' || kilate_limpio ||
            CASE WHEN prod_limpio <> 'Residuo' THEN ' ' || modelo_limpio ELSE '' END ||
            CASE WHEN medida_limpia <> '' THEN ' ' || medida_limpia ELSE '' END ||
            CASE WHEN imp_limpio <> '' THEN ' ' || imp_limpio ELSE '' END ||
            CASE WHEN prod_limpio IN ('Pulsera', 'Collar') OR (prod_limpio = 'Cadena' AND proc_tb <> '') THEN ' T/B' ELSE '' END ||
            CASE WHEN prod_limpio IN ('Pulsera', 'Collar') AND ensamble_brc <> '' THEN ' ' || ensamble_brc ELSE '' END ||
            CASE WHEN prod_limpio IN ('Pulsera', 'Collar') AND ensamble_e <> '' THEN ' ' || ensamble_e ELSE '' END ||
            CASE WHEN prod_limpio NOT IN ('Broche', 'Residuo') AND proc_rq <> '' THEN ' ' || proc_rq ELSE '' END ||
            CASE WHEN prod_limpio NOT IN ('Broche', 'Residuo') AND proc_l <> '' THEN ' ' || proc_l ELSE '' END,
        '  ', ' '), '  ', ' '), '  ', ' ')) AS nombre_estandar,

        CASE 
            WHEN prod_limpio = 'Residuo' THEN 'Residuo'
            WHEN prod_limpio = 'Broche' THEN 'IMPORTACION / Broche / ' || modelo_limpio
            WHEN prod_limpio IN ('Pulsera', 'Collar') THEN
                (CASE 
                    WHEN proc_l = 'L' THEN 'LUSTRADO'
                    WHEN proc_rq = 'R/Q' THEN 'REFINADO QUIMICO'
                    ELSE 'ENGANCHE'
                END) || ' / ' || prod_limpio || ' / ' || modelo_limpio
            ELSE 
                (CASE 
                    WHEN proc_l = 'L' THEN 'LUSTRADO'
                    WHEN proc_rq = 'R/Q' THEN 'REFINADO QUIMICO'
                    WHEN proc_tb = 'T/B' THEN 'TALLADO BRILLANTE'
                    ELSE 'IMPORTACION'
                END) || ' / ' || prod_limpio || ' / ' || modelo_limpio
        END AS categoria_estandar
    FROM LimpiezaTokens
)
SELECT 
    CASE WHEN fila_num = 1 THEN nombre_estandar ELSE '' END AS "Nombre",
    CASE WHEN fila_num = 1 THEN 'Bienes' ELSE '' END AS "Tipo de producto",
    CASE WHEN fila_num = 1 THEN cod_articulo ELSE '' END AS "Referencia interna",
    CASE WHEN fila_num = 1 THEN categoria_estandar ELSE '' END AS "Categoría del producto/Nombre",
    CASE WHEN fila_num = 1 THEN kilate_limpio ELSE '' END AS "Etiquetas/Nombre",
    CASE 
        WHEN fila_num = 1 THEN 
            CASE WHEN nombre_estandar LIKE '%Imp.' AND prod_limpio IN ('Cadena', 'Broche') THEN 'VERDADERO' ELSE 'FALSO' END
        ELSE '' 
    END AS "Compras",
    CASE 
        WHEN fila_num = 1 THEN 
            CASE WHEN categoria_estandar LIKE 'LUSTRADO%' OR nombre_estandar LIKE '% L' THEN 'VERDADERO' ELSE 'FALSO' END
        ELSE '' 
    END AS "Ventas",
    COALESCE(atributo_limpio, '') AS "Atributos del producto/Atributo",
    COALESCE(valor_limpio, '') AS "Atributos del producto/Valores/Valor"
FROM EnsambladoFinal
ORDER BY cod_articulo ASC, fila_num ASC;