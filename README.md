### PGC_Chord

Projeto de Graduação em Computação pela UFABC sob orientação do Prof. Dr. Vladimir E. M. Rocha

O foco do projeto é analisar a convergência de buscas e replicação de nós baseada em saltos no protocolo Chord utilizando o simulador PeerSim. Adaptado de https://peersim.sourceforge.net/code/chord.tar.gz

## Requisitos

- Java
- Ruby
- Bundle para gerenciar gems Ruby
- PeerSim JARs e bibliotecas na pasta `lib/`

## Comandos

### Compilar o Projeto

```bash
make compile
```

### Executar Experimento Dinâmico
```bash
make exp size=<tamanho_da_rede>
```
Este comando executa um experimento onde a rede é configurada com `set_dynamic.rb` e simula utilizando o arquivo de configuração correspondente.

### Experimento Dinâmico Personalizado
```bash
make dynamic_exp size=<tamanho_da_rede> op=<operação> amount=<quantidade>
```
Este comando permite personalizar a operação dinâmica da rede. Os parâmetros são:
- size: Tamanho da rede.
- op: Operação a ser realizada (add ou remove).
- amount: Quantidade de nós a serem adicionados ou removidos, em porcentagem.

### Experimento Dinâmico Fixo
```bash
make fixed_dynamic_exp size=<tamanho_da_rede>
```
Este comando executa um experimento dinâmico fixo, onde uma série de operações de adição e remoção de nós é realizada na rede, utilizando o arquivo de configuração correspondente.

### Gerar Gráficos
```bash
make generate_charts
```
Este comando gera gráficos a partir dos resultados das simulações utilizando scripts Ruby.

### Gerar Gráficos Filtrados
```bash
make generate_charts_filtered network=<tamanho_da_rede>
```
Este comando gera gráficos filtrados por uma rede específica.

### Gerar Gráfico de Regressão de um Range
```bash
make generate_regression network=<tamanho_da_rede> start_level=<nível_inicial> end_level=<nível_final>
```
Este comando gera o gráfico da regressão linear dentro do range informado