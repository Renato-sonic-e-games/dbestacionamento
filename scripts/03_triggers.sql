use estacionamento_db;

delimiter $$

create trigger trg_contratos_gerar_mensalidades
after insert on contratos
for each row
begin
    declare v_indice int default 1;
    declare v_valor_parcela decimal(10, 2);
    declare v_data_vencimento date;

    if new.forma_pagamento = 'a_vista' then
        insert into pagamentos (
            id_contrato,
            id_locacao,
            numero_parcela,
            valor,
            data_vencimento,
            data_pagamento
        ) values (
            new.id_contrato,
            null,
            null,
            new.valor_total,
            new.data_inicio,
            new.data_inicio
        );
    elseif new.quantidade_parcelas is not null and new.quantidade_parcelas > 0 then
        set v_valor_parcela = new.valor_total / new.quantidade_parcelas;

        while v_indice <= new.quantidade_parcelas do
            set v_data_vencimento = DATE_ADD(new.data_inicio, interval (v_indice - 1) month);

            insert into pagamentos (
                id_contrato,
                id_locacao,
                numero_parcela,
                valor,
                data_vencimento,
                data_pagamento
            ) values (
                new.id_contrato,
                null,
                v_indice,
                v_valor_parcela,
                v_data_vencimento,
                null
            );

            set v_indice = v_indice + 1;
        end while;
    end if;
end$$

create trigger trg_periodos_historico_precos
after update on periodos
for each row
begin
    if old.valor_vaga <> new.valor_vaga then
        insert into historico_precos (
            id_periodo,
            data_alteracao,
            preco_antigo,
            preco_novo,
            usuario
        ) values (
            new.id_periodo,
            NOW(),
            old.valor_vaga,
            new.valor_vaga,
            USER()
        );
    end if;
end$$

delimiter ;
