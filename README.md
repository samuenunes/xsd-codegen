# **Gerador de Código Java a partir de Schemas XSD**

Este projeto é uma ferramenta de automação para gerar classes Java a partir de múltiplos arquivos de schema XML (.xsd), como os utilizados na Nota Fiscal Eletrônica (NF-e).  
Ele utiliza um script Bash para orquestrar o Maven, criando um subprojeto para cada schema, gerando as classes e, ao final, organizando apenas os arquivos .java em uma estrutura de pastas limpa.

## **Pré-requisitos**

* JDK 1.8  
* Apache Maven  
* Um ambiente Linux ou compatível com Bash (como WSL no Windows ou macOS).

## **Estrutura do Projeto**

Para que a automação funcione corretamente, o projeto deve seguir esta estrutura:  
.  
├── generate\_all.sh         \# Script principal de automação  
├── pom.xml                 \# Arquivo de configuração do Maven  
├── .gitignore              \# Arquivo para ignorar arquivos gerados  
├── README.md               \# Este arquivo  
└── src/  
    └── main/  
        └── resources/  
            ├── binding/  
            │   └── bindings.xjb    \# Arquivo de customização do JAXB  
            └── xsd\_source/         \# PASTA DE ENTRADA PARA OS SCHEMAS  
                ├── eventoA\_v1.00.xsd  
                ├── tiposComuns\_v1.00.xsd  
                └── ... (coloque todos os seus .xsd aqui)

## **Como Usar**

### **1\. Configurar o Script generate\_all.sh**

Abra o arquivo generate\_all.sh e ajuste as seguintes variáveis de configuração no topo do arquivo:

* **COMMON\_XSDS**: Adicione a esta lista os nomes de todos os arquivos XSD que são "comuns", ou seja, que são importados por outros schemas.  
  COMMON\_XSDS=("tiposComuns\_v1.00.xsd" "outroSchemaComum.xsd")

* **PACKAGE\_PREFIX**: Defina a parte fixa do package Java que será usado para as classes geradas. O nome do projeto será adicionado ao final deste prefixo.  
  PACKAGE\_PREFIX="br.com.suaempresa.projeto.modelo.eventos"

### **2\. Adicionar os Schemas**

Coloque **todos** os seus arquivos .xsd na pasta src/main/resources/xsd\_source/.

### **3\. Executar o Script**

Abra um terminal na raiz do projeto e execute os seguintes comandos:  
\# 1\. Dê permissão de execução para o script (apenas uma vez)  
chmod \+x generate\_all.sh

\# 2\. Execute a automação  
./generate\_all.sh

### **4\. Obter o Resultado**

Após a execução, uma nova pasta chamada generated\_clean/ será criada na raiz do projeto. Dentro dela, você encontrará os arquivos .java organizados em subpastas, prontos para serem copiados para o seu projeto final.  
generated\_clean/  
├── eventoA/  
│   ├── EventoA.java  
│   └── ObjectFactory.java  
├── eventoB/  
│   └── ...  
└── ...  
