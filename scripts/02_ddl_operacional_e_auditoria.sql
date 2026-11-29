use estacionamento_db;

create table contratos (
    id_contrato int primary key auto_increment,
    id_cliente int not null,
    id_evento int,
    quantidade_vagas int not null,
    data_inicio date not null,
    data_fim date not null,
    forma_pagamento varchar(15) not null,
    quantidade_parcelas int,
    valor_total decimal(10, 2) not null,
    foreign key (id_cliente) references clientes(id_cliente),
    foreign key (id_evento) references eventos(id_evento),
    check (forma_pagamento in ('a_vista', 'parcelado')),
    check (quantidade_vagas > 0),
    check (data_fim >= data_inicio),
    check (valor_total >= 0),
    check (
        (forma_pagamento = 'a_vista' and quantidade_parcelas is null)
        or (forma_pagamento = 'parcelado' and quantidade_parcelas > 0)
    )
);

create table contrato_vagas (
    id_contrato_vaga int primary key auto_increment,
    id_contrato int not null,
    id_vaga int not null,
    id_periodo int not null,
    foreign key (id_contrato) references contratos(id_contrato),
    foreign key (id_vaga) references vagas(id_vaga),
    foreign key (id_periodo) references periodos(id_periodo)
);

create table locacoes (
    id_locacao int primary key auto_increment,
    id_vaga int not null,
    id_periodo int not null,
    id_veiculo int not null,
    id_convenio int,
    comprovante_apresentado boolean not null default false,
    data_hora_entrada datetime not null,
    data_hora_saida datetime,
    foreign key (id_vaga) references vagas(id_vaga),
    foreign key (id_periodo) references periodos(id_periodo),
    foreign key (id_veiculo) references veiculos(id_veiculo),
    foreign key (id_convenio) references convenios(id_convenio),
    check (data_hora_saida is null or data_hora_saida >= data_hora_entrada)
);

create table pagamentos (
    id_pagamento int primary key auto_increment,
    id_contrato int,
    id_locacao int,
    numero_parcela int,
    valor decimal(10, 2) not null,
    data_vencimento date not null,
    data_pagamento date,
    foreign key (id_contrato) references contratos(id_contrato),
    foreign key (id_locacao) references locacoes(id_locacao),
    check (valor >= 0),
    check (numero_parcela is null or numero_parcela > 0)
);

create table contratos_finalizados (
    id_contrato_finalizado int primary key auto_increment,
    id_contrato_original int not null unique,
    id_cliente int not null,
    id_evento int,
    quantidade_vagas int not null,
    data_inicio date not null,
    data_fim date not null,
    forma_pagamento varchar(15) not null,
    quantidade_parcelas int,
    valor_total decimal(10, 2) not null,
    data_arquivamento datetime not null,
    foreign key (id_cliente) references clientes(id_cliente),
    foreign key (id_evento) references eventos(id_evento)
);

create table historico_precos (
    id_historico int primary key auto_increment,
    id_periodo int not null,
    data_alteracao datetime not null,
    preco_antigo decimal(10, 2) not null,
    preco_novo decimal(10, 2) not null,
    usuario varchar(100) not null,
    foreign key (id_periodo) references periodos(id_periodo),
    check (preco_antigo >= 0 and preco_novo >= 0)
);
