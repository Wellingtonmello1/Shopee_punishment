WITH managed AS ( -- seller gerenciado
    SELECT DISTINCT 
        CAST(shop_id AS VARCHAR) AS shop_id,
        array_join(array_agg(DISTINCT cluster), ', ') AS cluster,
        array_join(array_agg(DISTINCT rm_email), ', ') AS rm_email
    FROM brbi_bdcluster.rm_accounts_view
    WHERE grass_month = DATE_TRUNC('MONTH', DATE(CURRENT_TIMESTAMP AT TIME ZONE 'America/Sao_Paulo'))
    GROUP BY shop_id
),

oklist AS ( -- seller oklist
    SELECT DISTINCT 
        CAST(a.shop_id AS VARCHAR) AS shop_id,
        array_join(array_agg(DISTINCT list), ', ') AS categoria_oklist
    FROM brbi_listings.sellers_oklist_br a
    GROUP BY a.shop_id
)

SELECT DISTINCT  
    pd.grass_region,
    pd.grass_date,
    pd.enter_queue_datetime,
    pd.last_modified_datetime,
    pd.met_sla,
    pd.shop_review_status,
    pd.violated_policy,
    pd.shop_id,
    pd.shop_name,
    CASE WHEN m.shop_id IS NOT NULL THEN 'is Managed' ELSE 'Not Managed' END AS is_managed,
    CASE WHEN o.shop_id IS NOT NULL THEN 'is oklist' ELSE 'Not is Oklist' END AS is_oklist,
    pd.user_id,
    pd.shop_type,
    pd.l14d_gross_ado,
    pd.l14d_gross_adgmv_usd,
    CAST(COUNT(DISTINCT orders.order_id) AS DECIMAL(18,2)) / 30  AS ado_30D,                       
    --COUNT(DISTINCT orders.order_id) AS count_orders_30D,                                          
    SUM(orders.gmv) AS gmv_30D,                                                                    
    pd.admin_url,
    pd.reviewer,
    pd.remark
FROM mp_order.dwd_order_item_all_ent_df__br_s0_live orders
FULL OUTER JOIN brbi_listings.punishment_data pd

    ON TRY_CAST(pd.shop_id AS INTEGER) = orders.shop_id
LEFT JOIN managed m 
    ON m.shop_id = pd.shop_id
LEFT JOIN oklist o 
    ON o.shop_id = pd.shop_id


WHERE DATE(FROM_UNIXTIME(orders.create_timestamp)) 
      BETWEEN DATE(CURRENT_TIMESTAMP AT TIME ZONE 'America/Sao_Paulo') - INTERVAL '1' DAY
          AND DATE(CURRENT_TIMESTAMP AT TIME ZONE 'America/Sao_Paulo')
GROUP BY 
    pd.shop_id,
    pd.grass_date,
    pd.shop_name,
    pd.grass_region,
    pd.enter_queue_datetime,
    pd.last_modified_datetime,
    pd.met_sla,
    pd.shop_review_status,
    pd.violated_policy,
    pd.user_id,
    pd.shop_type,
    pd.l14d_gross_ado,
    pd.l14d_gross_adgmv_usd,
    pd.admin_url,
    pd.reviewer,
    pd.remark,
    m.shop_id,
    o.shop_id;
