### PGC Chord DHT

Projeto de Graduação em Computação pela UFABC sob orientação do Prof. Dr. Vladimir E. M. Rocha

O foco do projeto é analisar a convergência de buscas e replicação de nós baseada em saltos no protocolo Chord utilizando o simulador PeerSim. Adaptado de https://peersim.sourceforge.net/code/chord.tar.gz

## Requisitos

- Java
- Ruby
- Bundle para gerenciar gems Ruby
- PeerSim JARs e bibliotecas na pasta `lib/`

## Utilizando Docker:

Construir a imagem:
```shell
docker compose build
```
Entrar no bash:
```shell
make bash
```
| docker compose down --remove-orphans && docker compose run app

Dentro do bash é possível utilizar todos os comando abaixo:

## Comandos

### Compilar o Projeto

```shell
make compile
```

### Instalar as Dependências do Ruby
```shell
bundle install
```

### Executar Experimento
```shell
make exp network=<tamanho_da_rede>
```

### Experimento Dinâmico Personalizado
Este comando executa um experimento onde a rede é configurada com `set_dynamic.rb` e simula utilizando o arquivo de configuração correspondente. Além disso, o comando permite personalizar a operação dinâmica da rede. Os parâmetros são:
- network: Tamanho da rede.
- op: Operação a ser realizada (add ou remove).
- amount: Quantidade de nós a serem adicionados ou removidos, em porcentagem.
```shell
make dynamic_exp network=<tamanho_da_rede> op=<operação> amount=<quantidade>
```

### Experimento Dinâmico Fixo
Este comando executa um experimento dinâmico fixo, onde uma série de operações de adição e remoção de nós é realizada na rede, utilizando o arquivo de configuração correspondente.
```shell
make fixed_dynamic_exp network=<tamanho_da_rede>
```

### Gerar Gráficos (Ruby)
Este comando gera todos os gráficos a partir dos resultados das simulações.
```shell
make generate_charts
```

### Gerar Gráficos Filtrados (Ruby)
Este comando gera os gráficos filtrados por uma rede específica. No atributo `seed` é possível passar tanto o número da seed, por exemplo `seed=1234567890`, ou `seed=all` para gerar o gráfico com todas as seeds disponíveis para aquele tamanho de rede.
```shell
make generate_charts_filtered network=<tamanho_da_rede> seed=<número_da_seed>
```

### Gerar Gráfico de Regressão de um Range (Ruby)
Este comando gera o gráfico da regressão linear dentro do range informado.
```shell
make generate_regression network=<tamanho_da_rede> start_level=<nível_inicial> end_level=<nível_final>
```
