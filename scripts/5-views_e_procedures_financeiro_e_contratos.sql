use estacionamento_db;

create view vw_pagamentos_recebidos as
select
    YEAR(data_pagamento) as ano,
    MONTH(data_pagamento) as mes,
    SUM(valor) as total_recebido
from pagamentos
where data_pagamento is not null
group by YEAR(data_pagamento), MONTH(data_pagamento);

create view vw_pagamentos_a_receber as
select
    YEAR(data_vencimento) as ano,
    MONTH(data_vencimento) as mes,
    SUM(valor) as total_a_receber
from pagamentos
where data_pagamento is null
group by YEAR(data_vencimento), MONTH(data_vencimento);

delimiter $$

create procedure sp_consultar_total_financeiro(
    in p_mes int,
    in p_ano int
)
begin
    declare v_total_recebido decimal(10, 2);
    declare v_total_a_receber decimal(10, 2);

    select COALESCE(SUM(valor), 0.00)
    into v_total_recebido
    from pagamentos
    where data_pagamento is not null
      and MONTH(data_pagamento) = p_mes
      and YEAR(data_pagamento) = p_ano;

    select COALESCE(SUM(valor), 0.00)
    into v_total_a_receber
    from pagamentos
    where data_pagamento is null
      and MONTH(data_vencimento) = p_mes
      and YEAR(data_vencimento) = p_ano;

    select
        p_mes as mes,
        p_ano as ano,
        v_total_recebido as total_recebido,
        v_total_a_receber as total_a_receber;
end$$

create procedure sp_gerar_inadimplentes()
begin
    declare v_mes_anterior int;
    declare v_ano_referencia int;

    set v_mes_anterior = MONTH(DATE_SUB(CURDATE(), interval 1 month));
    set v_ano_referencia = YEAR(DATE_SUB(CURDATE(), interval 1 month));

    drop temporary table if exists inadimplentes;

    create temporary table inadimplentes as
    select
        cl.id_cliente,
        cl.nome,
        cl.cpf,
        cl.cnpj,
        cl.endereco,
        cl.cep,
        ct.id_contrato,
        p.numero_parcela,
        p.data_vencimento,
        p.valor as valor_em_atraso
    from pagamentos p
    inner join contratos ct on ct.id_contrato = p.id_contrato
    inner join clientes cl on cl.id_cliente = ct.id_cliente
    where p.data_pagamento is null
      and MONTH(p.data_vencimento) = v_mes_anterior
      and YEAR(p.data_vencimento) = v_ano_referencia;

    select * from inadimplentes;
end$$

create procedure sp_arquivar_contratos_finalizados()
begin
    start transaction;

    insert into contratos_finalizados (
        id_contrato_original,
        id_cliente,
        id_evento,
        quantidade_vagas,
        data_inicio,
        data_fim,
        forma_pagamento,
        quantidade_parcelas,
        valor_total,
        data_arquivamento
    )
    select
        c.id_contrato,
        c.id_cliente,
        c.id_evento,
        c.quantidade_vagas,
        c.data_inicio,
        c.data_fim,
        c.forma_pagamento,
        c.quantidade_parcelas,
        c.valor_total,
        NOW()
    from contratos c
    where c.data_fim < CURDATE()
      and c.id_contrato not in (
          select p.id_contrato
          from pagamentos p
          where p.id_contrato is not null
            and p.data_pagamento is null
      );

    delete from contrato_vagas
    where id_contrato in (
        select id_contrato_original from contratos_finalizados
    );

    delete from pagamentos
    where id_contrato in (
        select id_contrato_original from contratos_finalizados
    );

    delete from contratos
    where id_contrato in (
        select id_contrato_original from contratos_finalizados
    );

    commit;
end$$

delimiter ;
