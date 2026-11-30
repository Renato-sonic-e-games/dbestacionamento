use estacionamento_db;

insert into clientes (nome, tipo_cliente, cpf, cnpj, telefone, endereco, cep) values
('carlos eduardo mendes', 'regular', '123.456.789-01', null, '11987654321', 'rua das palmeiras, 245, apto 42', '01426-001'),
('mariana costa ribeiro', 'regular', '234.567.890-12', null, '11976543210', 'avenida paulista, 1578, conj 804', '01310-200'),
('roberto almeida prado', 'regular', '345.678.901-23', null, '11965432109', 'rua augusta, 912, bloco b', '01304-001'),
('fernanda lima souza', 'regular', '456.789.012-34', null, '11954321098', 'rua vergueiro, 3185, casa 2', '04101-300'),
('technova sistemas ltda', 'juridico', null, '11.222.333/0001-81', '1132104500', 'avenida faria lima, 3477, 12 andar', '04538-133'),
('agrobrasil eventos sa', 'juridico', null, '22.333.444/0001-92', '1133445566', 'avenida olavo fontoura, 1209', '02012-021'),
('clinica vida plena ltda', 'juridico', null, '33.444.555/0001-03', '1130889900', 'rua joaquim floriano, 720, sala 10', '04534-003'),
('prime producoes ltda', 'juridico', null, '44.555.666/0001-14', '1135557788', 'rua frei caneca, 569, sala 302', '01307-001'),
('lucas oliveira santos', 'avulso', '567.890.123-45', null, '11943210987', null, null),
('patricia gomes ferreira', 'avulso', '678.901.234-56', null, '11932109876', null, null),
('cliente rotativo balcao', 'avulso', null, null, null, null, null);

insert into veiculos (id_cliente, placa, modelo, cor) values
(1, 'bra2e19', 'corolla', 'prata'),
(2, 'qwe4r56', 'hr-v', 'branco'),
(3, 'zxc7v89', 'compass', 'preto'),
(4, 'rty1u23', 'fazer 250', 'azul'),
(5, 'tcn5a10', 'nivus', 'cinza'),
(5, 'tcn5a11', 'virtus', 'cinza'),
(7, 'vdp8m20', 'equinox', 'branco'),
(9, 'avl9k01', 'hb20', 'vermelho'),
(10, 'avl9k02', 'pulse', 'cinza'),
(11, 'rot3x99', 'onix', 'prata');

insert into periodos (descricao, horario_inicio, horario_fim, valor_vaga) values
('diurno', '08:00:00', '17:59:59', 30.00),
('pernoite', '18:00:00', '07:59:59', 20.00);

insert into vagas (numero_vaga, ativa) values
(101, true),
(102, true),
(103, true),
(104, true),
(105, true),
(201, true),
(202, true),
(203, true),
(204, true),
(205, false);

insert into convenios (nome_empresa, cnpj, percentual_desconto, ativo) values
('academia corpo em movimento', '55.666.777/0001-25', 30.00, true),
('supermercado bompreco', '66.777.888/0001-36', 50.00, true),
('restaurante sabor nobre', '77.888.999/0001-47', 20.00, true),
('livraria antiga', '88.999.000/0001-58', 15.00, false);

insert into eventos (nome_evento, tipo_evento) values
('expoagro sudeste', 'feira_agroindustrial'),
('festival rock in concert', 'show'),
('o auto da compadecida', 'peca_teatral');

insert into contratos (
    id_cliente, id_evento, quantidade_vagas,
    data_inicio, data_fim, forma_pagamento, quantidade_parcelas, valor_total
) values
(1, null, 1, CURDATE(), DATE_ADD(CURDATE(), interval 3 month), 'a_vista', null, 900.00),
(2, null, 1, DATE_SUB(CURDATE(), interval 2 month), DATE_ADD(CURDATE(), interval 1 month), 'parcelado', 3, 600.00),
(5, null, 2, DATE_SUB(CURDATE(), interval 1 month), DATE_ADD(CURDATE(), interval 3 month), 'parcelado', 4, 2400.00),
(7, null, 1, DATE_SUB(CURDATE(), interval 1 month), DATE_ADD(CURDATE(), interval 2 month), 'parcelado', 3, 1350.00),
(8, 3, 2, DATE_SUB(CURDATE(), interval 1 day), DATE_ADD(CURDATE(), interval 3 day), 'a_vista', null, 200.00),
(6, 1, 2, DATE_ADD(CURDATE(), interval 5 day), DATE_ADD(CURDATE(), interval 9 day), 'a_vista', null, 300.00),
(3, null, 1, DATE_SUB(CURDATE(), interval 4 month), DATE_SUB(CURDATE(), interval 2 month), 'parcelado', 2, 600.00),
(8, 2, 2, DATE_SUB(CURDATE(), interval 20 day), DATE_SUB(CURDATE(), interval 18 day), 'a_vista', null, 120.00);

insert into contrato_vagas (id_contrato, id_vaga, id_periodo) values
(1, 1, 1),
(2, 1, 2),
(3, 2, 1),
(3, 3, 1),
(4, 4, 1),
(4, 4, 2),
(5, 6, 2),
(5, 7, 2),
(6, 6, 1),
(6, 7, 1),
(7, 5, 1),
(8, 8, 2),
(8, 9, 2);

update pagamentos
set data_pagamento = data_vencimento
where id_contrato = 2 and numero_parcela = 1;

update pagamentos
set data_pagamento = data_vencimento
where id_contrato = 3 and numero_parcela in (1, 2);

update pagamentos
set data_pagamento = data_vencimento
where id_contrato = 7;

insert into locacoes (
    id_vaga, id_periodo, id_veiculo, id_convenio,
    comprovante_apresentado, data_hora_entrada, data_hora_saida
) values
(5, 1, 8, 2, true, DATE_SUB(NOW(), interval 3 hour), DATE_SUB(NOW(), interval 1 hour)),
(8, 1, 9, 1, false, DATE_SUB(NOW(), interval 5 hour), DATE_SUB(NOW(), interval 2 hour)),
(5, 1, 10, 3, false, DATE_SUB(NOW(), interval 35 minute), null);

insert into pagamentos (
    id_contrato, id_locacao, numero_parcela, valor, data_vencimento, data_pagamento
) values
(null, 1, null, 15.00, CURDATE(), CURDATE()),
(null, 2, null, 30.00, CURDATE(), CURDATE());
