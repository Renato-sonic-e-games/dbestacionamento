use estacionamento_db;

create view vw_vagas_disponiveis as
select
    v.id_vaga,
    v.numero_vaga,
    p.descricao as periodo_disponivel,
    p.valor_vaga
from vagas v, periodos p
where v.ativa = true
  and (v.id_vaga, p.id_periodo) not in (
      select cv.id_vaga, cv.id_periodo
      from contrato_vagas cv
      inner join contratos c on c.id_contrato = cv.id_contrato
      where CURDATE() between c.data_inicio and c.data_fim
  )
  and (v.id_vaga, p.id_periodo) not in (
      select l.id_vaga, l.id_periodo
      from locacoes l
      where l.data_hora_saida is null
  );

delimiter $$

create procedure sp_consultar_vagas_disponiveis(
    in p_data_inicio date,
    in p_data_fim date
)
begin
    select
        v.id_vaga,
        v.numero_vaga,
        p.descricao as periodo_disponivel,
        p.valor_vaga
    from vagas v, periodos p
    where v.ativa = true
      and (v.id_vaga, p.id_periodo) not in (
          select cv.id_vaga, cv.id_periodo
          from contrato_vagas cv
          inner join contratos c on c.id_contrato = cv.id_contrato
          where c.data_inicio <= p_data_fim
            and c.data_fim >= p_data_inicio
      )
      and not (
          CURDATE() between p_data_inicio and p_data_fim
          and (v.id_vaga, p.id_periodo) in (
              select l.id_vaga, l.id_periodo
              from locacoes l
              where l.data_hora_saida is null
          )
      )
    order by v.numero_vaga, p.id_periodo;
end$$

create procedure sp_proxima_vaga_avulso()
begin
    declare v_id_periodo int;

    select id_periodo
    into v_id_periodo
    from periodos
    where (horario_inicio <= horario_fim and CURTIME() between horario_inicio and horario_fim)
       or (horario_inicio > horario_fim and (CURTIME() >= horario_inicio or CURTIME() <= horario_fim))
    limit 1;

    select
        v.numero_vaga as proxima_vaga_disponivel,
        p.descricao as periodo_atual,
        p.valor_vaga
    from vagas v
    inner join periodos p on p.id_periodo = v_id_periodo
    where v.ativa = true
      and v.id_vaga not in (
          select cv.id_vaga
          from contrato_vagas cv
          inner join contratos c on c.id_contrato = cv.id_contrato
          where cv.id_periodo = v_id_periodo
            and CURDATE() between c.data_inicio and c.data_fim
      )
      and v.id_vaga not in (
          select l.id_vaga
          from locacoes l
          where l.data_hora_saida is null
      )
    order by v.numero_vaga asc
    limit 1;
end$$

create procedure sp_finalizar_locacao_avulso(
    in p_id_locacao int,
    in p_apresentou_comprovante boolean
)
begin
    declare v_id_periodo int;
    declare v_id_convenio int;
    declare v_saida_atual datetime;
    declare v_valor decimal(10, 2);
    declare v_desconto decimal(5, 2) default 0.00;

    select id_periodo, id_convenio, data_hora_saida
    into v_id_periodo, v_id_convenio, v_saida_atual
    from locacoes
    where id_locacao = p_id_locacao;

    if v_id_periodo is not null and v_saida_atual is null then
        select valor_vaga
        into v_valor
        from periodos
        where id_periodo = v_id_periodo;

        if p_apresentou_comprovante = true and v_id_convenio is not null then
            select COALESCE(percentual_desconto, 0.00)
            into v_desconto
            from convenios
            where id_convenio = v_id_convenio
              and ativo = true;

            set v_valor = v_valor - (v_valor * v_desconto / 100);
        end if;

        update locacoes
        set comprovante_apresentado = p_apresentou_comprovante,
            data_hora_saida = NOW()
        where id_locacao = p_id_locacao;

        insert into pagamentos (
            id_contrato,
            id_locacao,
            numero_parcela,
            valor,
            data_vencimento,
            data_pagamento
        ) values (
            null,
            p_id_locacao,
            null,
            v_valor,
            CURDATE(),
            CURDATE()
        );
    end if;
end$$

delimiter ;
