CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE animais (
  id           SERIAL PRIMARY KEY,
  nome         TEXT NOT NULL,
  especie      TEXT NOT NULL,
  idade        TEXT NOT NULL,
  porte        TEXT NOT NULL,
  temperamento TEXT NOT NULL,
  historia     TEXT NOT NULL,
  foto         TEXT NOT NULL
);

CREATE TABLE usuarios (
  id         SERIAL PRIMARY KEY,
  usuario    TEXT NOT NULL UNIQUE,
  senha_hash TEXT NOT NULL
);

CREATE TABLE favoritos (
  usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  animal_id  INTEGER NOT NULL REFERENCES animais(id) ON DELETE CASCADE,
  PRIMARY KEY (usuario_id, animal_id)
);

INSERT INTO usuarios (usuario, senha_hash) VALUES ('admin', crypt('1234', gen_salt('bf')));

INSERT INTO animais (nome, especie, idade, porte, temperamento, historia, foto) VALUES
  ('Thor', 'Cão', '3 anos', 'Grande', 'Brincalhão e leal', 'Foi resgatado de uma obra abandonada e adora correr no pátio do abrigo.', 'thor.jpg'),
  ('Mia', 'Gato', '1 ano', 'Pequeno', 'Calma e carinhosa', 'Foi encontrada ainda filhote em uma caixa de papelão na porta do abrigo.', 'mia.jpg'),
  ('Bidu', 'Cão', '6 meses', 'Pequeno', 'Agitado e curioso', 'Nasceu de uma ninhada resgatada e adora brincar com qualquer bolinha.', 'bidu.jpg'),
  ('Luna', 'Gato', '4 anos', 'Médio', 'Independente e dócil', 'Veio de uma família que se mudou e não pôde levá-la. Gosta de janelas ensolaradas.', 'luna.jpg'),
  ('Rex', 'Cão', '7 anos', 'Médio', 'Tranquilo e protetor', 'Viveu muitos anos nas ruas do bairro e hoje procura um lar sossegado.', 'rex.jpg'),
  ('Nina', 'Gato', '2 anos', 'Pequeno', 'Sociável e brincalhona', 'Foi resgatada de um telhado após uma chuva forte e se deu bem com todos os outros gatos.', 'nina.jpg'),
  ('Mel', 'Cão', '2 anos', 'Médio', 'Carinhosa e esperta', 'Apareceu na feira do bairro e passou a seguir os voluntários do abrigo.', 'thor.jpg'),
  ('Simba', 'Gato', '3 anos', 'Médio', 'Curioso e confiante', 'Foi entregue ao abrigo por um morador que não podia mais cuidar dele.', 'mia.jpg'),
  ('Paçoca', 'Cão', '1 ano', 'Pequeno', 'Alegre e agitado', 'Foi resgatado perto da rodoviária e hoje adora brincar com outros cães.', 'bidu.jpg'),
  ('Frida', 'Gato', '5 anos', 'Médio', 'Calma e observadora', 'Vivia no pátio de uma escola e gosta de lugares silenciosos.', 'luna.jpg'),
  ('Bob', 'Cão', '4 anos', 'Grande', 'Dócil e companheiro', 'Foi encontrado na beira da estrada e se recuperou bem no abrigo.', 'rex.jpg'),
  ('Amora', 'Gato', '8 meses', 'Pequeno', 'Brincalhona e curiosa', 'Chegou junto com os irmãos e é a mais levada da turma.', 'nina.jpg'),
  ('Toby', 'Cão', '9 anos', 'Pequeno', 'Sossegado e carinhoso', 'Já é um senhorzinho e procura uma casa tranquila.', 'thor.jpg'),
  ('Salem', 'Gato', '2 anos', 'Médio', 'Reservado e dócil', 'Demora um pouco para confiar, mas depois não sai de perto.', 'mia.jpg'),
  ('Belinha', 'Cão', '5 anos', 'Pequeno', 'Meiga e obediente', 'Veio de um resgate feito por voluntários depois de uma enchente.', 'bidu.jpg'),
  ('Chico', 'Gato', '6 anos', 'Grande', 'Preguiçoso e amigável', 'Passa o dia dormindo e adora receber carinho na cabeça.', 'luna.jpg'),
  ('Pipoca', 'Cão', '10 meses', 'Médio', 'Muito ativa e brincalhona', 'Foi deixada no portão do abrigo e precisa de espaço para correr.', 'rex.jpg'),
  ('Cacau', 'Gato', '1 ano', 'Pequeno', 'Sociável e falante', 'Mia sempre que alguém chega e se dá bem com crianças.', 'nina.jpg'),
  ('Zeus', 'Cão', '6 anos', 'Grande', 'Calmo e protetor', 'Era cão de guarda de um galpão que fechou.', 'thor.jpg'),
  ('Lola', 'Gato', '3 anos', 'Pequeno', 'Carinhosa e tímida', 'Foi resgatada do motor de um carro parado.', 'mia.jpg'),
  ('Fred', 'Cão', '2 anos', 'Médio', 'Brincalhão e esperto', 'Aprende comandos rápido e gosta de passear.', 'bidu.jpg'),
  ('Mingau', 'Gato', '7 anos', 'Médio', 'Tranquilo e dócil', 'Perdeu o antigo tutor e procura um novo colo.', 'luna.jpg'),
  ('Jade', 'Cão', '3 anos', 'Grande', 'Leal e energética', 'Foi resgatada magrinha e hoje está saudável e cheia de energia.', 'rex.jpg'),
  ('Tom', 'Gato', '4 meses', 'Pequeno', 'Agitado e curioso', 'Foi achado sozinho em uma praça e foi criado na mamadeira.', 'nina.jpg'),
  ('Duque', 'Cão', '5 anos', 'Grande', 'Calmo e atencioso', 'Foi resgatado de um terreno baldio e gosta de ficar perto das pessoas.', 'rex.jpg'),
  ('Mimi', 'Gato', '2 anos', 'Pequeno', 'Meiga e quieta', 'Chegou ao abrigo depois de ser achada em um estacionamento.', 'mia.jpg'),
  ('Biscoito', 'Cão', '1 ano', 'Pequeno', 'Brincalhão e carinhoso', 'Foi doado ainda filhote e adora colo.', 'bidu.jpg'),
  ('Oliver', 'Gato', '4 anos', 'Médio', 'Tranquilo e curioso', 'Gosta de explorar caixas e dormir em lugares altos.', 'luna.jpg'),
  ('Maya', 'Cão', '3 anos', 'Médio', 'Esperta e ativa', 'Foi encontrada perto do mercado e aprende tudo rapidamente.', 'thor.jpg'),
  ('Floquinho', 'Gato', '5 meses', 'Pequeno', 'Agitado e brincalhão', 'Nasceu no abrigo e vive correndo atrás de bolinhas.', 'nina.jpg'),
  ('Apolo', 'Cão', '4 anos', 'Grande', 'Protetor e leal', 'Veio de um sítio onde já não podia ser cuidado.', 'rex.jpg'),
  ('Pandora', 'Gato', '3 anos', 'Médio', 'Independente e esperta', 'Foi resgatada de uma casa vazia.', 'luna.jpg'),
  ('Scooby', 'Cão', '8 anos', 'Grande', 'Manso e preguiçoso', 'Gosta de cochilar à sombra e procura um lar paciente.', 'thor.jpg'),
  ('Kiara', 'Gato', '1 ano', 'Pequeno', 'Carinhosa e falante', 'Foi deixada na porta de uma clínica parceira.', 'mia.jpg'),
  ('Marley', 'Cão', '2 anos', 'Grande', 'Energético e alegre', 'Precisa de passeios diários para gastar energia.', 'rex.jpg'),
  ('Bolinha', 'Gato', '6 anos', 'Grande', 'Dócil e comilão', 'Era de uma senhora que não conseguia mais cuidar dele.', 'nina.jpg'),
  ('Dora', 'Cão', '7 anos', 'Médio', 'Calma e companheira', 'Foi resgatada das ruas e se dá bem com todos.', 'bidu.jpg'),
  ('Ravi', 'Gato', '10 meses', 'Pequeno', 'Curioso e sociável', 'Foi encontrado miando embaixo de uma ponte.', 'luna.jpg'),
  ('Costelinha', 'Cão', '3 anos', 'Pequeno', 'Esperto e animado', 'Chegou muito magro e hoje está recuperado.', 'bidu.jpg'),
  ('Aurora', 'Gato', '8 anos', 'Médio', 'Sossegada e carinhosa', 'Procura uma casa calma para descansar.', 'mia.jpg'),
  ('Baruk', 'Cão', '5 anos', 'Grande', 'Obediente e tranquilo', 'Foi entregue por uma família que mudou de cidade.', 'thor.jpg'),
  ('Jujuba', 'Gato', '2 anos', 'Pequeno', 'Brincalhona e esperta', 'Adora brinquedos pendurados e barulho de sacola.', 'nina.jpg'),
  ('Sansão', 'Cão', '6 anos', 'Grande', 'Forte e gentil', 'Apesar do tamanho, é muito delicado com as pessoas.', 'rex.jpg'),
  ('Nick', 'Gato', '3 anos', 'Médio', 'Reservado e calmo', 'Aos poucos aprendeu a confiar nos voluntários.', 'luna.jpg'),
  ('Pretinha', 'Cão', '1 ano', 'Médio', 'Meiga e brincalhona', 'Foi resgatada junto com a mãe e agora espera adoção.', 'bidu.jpg');
