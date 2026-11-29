create database estacionamento_db;

use estacionamento_db;

create table clientes (
    id_cliente int primary key auto_increment,
    nome varchar(120) not null,
    tipo_cliente varchar(15) not null,
    cpf char(14) unique,
    cnpj char(18) unique,
    telefone varchar(20),
    endereco varchar(150),
    cep char(9),
    check (tipo_cliente in ('regular', 'juridico', 'avulso'))
);

create table veiculos (
    id_veiculo int primary key auto_increment,
    id_cliente int not null,
    placa char(7) not null unique,
    modelo varchar(60) not null,
    cor varchar(30) not null,
    foreign key (id_cliente) references clientes(id_cliente)
);

create table periodos (
    id_periodo int primary key auto_increment,
    descricao varchar(15) not null unique,
    horario_inicio time not null,
    horario_fim time not null,
    valor_vaga decimal(10, 2) not null,
    check (valor_vaga >= 0)
);

create table vagas (
    id_vaga int primary key auto_increment,
    numero_vaga int not null unique,
    ativa boolean not null default true,
    check (numero_vaga > 0)
);

create table convenios (
    id_convenio int primary key auto_increment,
    nome_empresa varchar(120) not null,
    cnpj char(18) not null unique,
    percentual_desconto decimal(5, 2) not null,
    ativo boolean not null default true,
    check (percentual_desconto between 0 and 100)
);

create table eventos (
    id_evento int primary key auto_increment,
    nome_evento varchar(150) not null,
    tipo_evento varchar(40) not null
);
