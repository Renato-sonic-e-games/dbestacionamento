use estacionamento_db;

select * from vw_vagas_disponiveis;

call sp_consultar_vagas_disponiveis(
    DATE_ADD(CURDATE(), interval 5 day),
    DATE_ADD(CURDATE(), interval 9 day)
);

select * from pagamentos order by id_pagamento;

call sp_proxima_vaga_avulso();

call sp_finalizar_locacao_avulso(3, true);

call sp_finalizar_locacao_avulso(3, true);

select * from vw_pagamentos_recebidos;

select * from vw_pagamentos_a_receber;

call sp_consultar_total_financeiro(MONTH(CURDATE()), YEAR(CURDATE()));

call sp_consultar_total_financeiro(
    MONTH(DATE_SUB(CURDATE(), interval 1 month)),
    YEAR(DATE_SUB(CURDATE(), interval 1 month))
);

call sp_gerar_inadimplentes();

call sp_gerar_inadimplentes();

call sp_arquivar_contratos_finalizados();

select * from contratos_finalizados;

select * from contratos;

update periodos set horario_inicio = '07:30:00' where descricao = 'diurno';

update periodos set horario_fim = '07:29:59' where descricao = 'pernoite';

select * from historico_precos;

update periodos set valor_vaga = 35.00 where descricao = 'diurno';

update periodos set valor_vaga = 25.00 where descricao = 'pernoite';

select * from historico_precos;
