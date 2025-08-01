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

## Formato dos arquivos gerados
### output2.txt
Este arquivo representa a saída bruta da simulação do Peersim - Chord.

Formato:
```md
Distribuição de Caminhos:
Tamanho <tamanho_do_caminho> - <quantidade>
...

HOP: <nível>
NODE <ID_do_nó> <número_de_caminhos>
END_HOP <nível>
```
Exemplo:
```txt
HOP: 2
NODE 2889 4846
END_HOP 2
```
Nível 2: Nó de ID 2889, contendo 4846 caminhos

### generated_output6.txt
Este arquivo representa a consolidação de um determidado experimento, aplicando a seleção dos n maiores nós por nível. Consome os `output2.txt`.

Formato:
```md
TOTAL <num_total_de_caminhos>
NODES <num_total_de_nós>
PER <n_maiores> <numero_de_caminos> <qtd_nós_selecionados>
```
Exemplo:
```txt
TOTAL 4926
NODES 67
PER 9 3985 9
```
Selecionando os 9 maiores nós do nível, totalizando 3985 caminhos (dos 4926 totais) e 9 nós selecionados (dos 67 totais).

Obs: O número selecionado pode ser menor que o alvo de seleção, pois o nível pode não conter a quantidade esperada.
Ex: `PER 9 4993 6`

### amount_ruby_<tamanho_da_rede>.txt
Este arquivo representa a consolidação de todos os experimentos de uma simulação para um tamanho de rede. Consome os arquivos `generated_output6.txt`.

Formato:
```txt
PER <n_maiores> <média_de_caminhos>
NODES <média_de_nós>
TOTAL <média_total_de_caminhos>
```
Exemplo:
```txt
PER 10 889.2489795918367
NODES 37.3795918367347
TOTAL 953.4448979591837
```
Selecioando os 10 maiores nós, totalizando uma média de 889.24 caminhos, com uma média de 37.37 nós totais e uma média de 953.44 caminhos totais no nível.

## Outros
### TreeExporter.java
O arquivo TreeExporter.java foi criado para gerar arquivos `.dot` no formato digraph para visualizar o grafo dos caminhos gerados pela simulação do Peersim e outras análises.
#### Função `exportReversePathTreesForAllNodes`:
Geração de grafos:
```java
public static void exportReversePathTreesForAllNodes(
  int size, String folder, BigInteger filterNode
)
```
`size` sendo o tamanho da rede e `folder` o diretório que será salvo o arquivo, ambos já existirão se for chamado dentro do `TrafficGenerator.java`. Em `filterNode` é possível passar o ID do nó que deseja filtrar, assim o grafo gerado levará em consideração apenas os caminhos que passam por aquele nó. Se for deixado como `null`, será gerado o grafo para toda a simulação (atenção para redes muito grandes).

No site https://dreampuf.github.io/GraphvizOnline é possível visualizar o grafo apenas colando o conteúdo do arquivo gerado.

Ex:
```txt
digraph G {
  21 -> 20;
  20 -> 15;
  20 -> 19;
}
```

#### Função `exportPathSizeComparison`:
Geração de análise de caminhos que passam por um determinado nó, focado em redes dinâmicas:
```java
public static void exportPathSizeComparison(
    BigInteger filterNode,
    int ogSize,
    int size,
    String folder)
```
- <b>filterNode</b>: ID do nó que deseja filtrar
- <b>ogSize</b>: Tamanho original da rede
- <b>size</b>: Tamanho atual da rede após adição ou remoção
- <b>folder</b>: Diretório que será salvo o arquivo
---

### Parâmetros de configuração adicionais
Todos os parâmetros a seguir são independentes, tendo seus valores padrão zero. Caso estejam em seu valor padrão, não terão nenhum efeito.

- **random_targets**:
Número de destinos aleatórios.
- **path_append**:
Número que será adicionado ao tamanho total do ArrayList contendo os caminhos da simulação. Não é necessário alterar manualmente seu valor, pois o `dynamic_exp` fará isso de forma automática.
- **min_index**:
Indica o ID mínimo que um nó deve ter para que seu caminho seja considerado. Por exemplo, para uma simulação de 50.000 nós, com adição de 20%: Se o min_index for 55.000, apenas os caminhos que passem pelo range de IDs `[55000, 60000)` serão considerados.
