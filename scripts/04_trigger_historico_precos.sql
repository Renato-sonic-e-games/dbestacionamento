use estacionamento_db;

delimiter $$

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
