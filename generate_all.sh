#!/bin/bash

XSD_SOURCE_DIR="src/main/resources/xsd_source"
TEMP_BUILD_DIR="generated_projects_temp"
CLEAN_OUTPUT_DIR="generated_clean"
POM_TEMPLATE="pom.xml"
BINDING_FILE_PATH="src/main/resources/binding/bindings.xjb"

#adicione mais se precisar
COMMON_XSDS=("tiposBasico_v1.03.xsd")

# defina o prefixo do seu package aqui
PACKAGE_PREFIX="com.leumas"

set -e
echo "=== Iniciando processo de geração de código em lote ==="
echo "Limpando e criando diretórios de trabalho..."
rm -rf "$TEMP_BUILD_DIR"
rm -rf "$CLEAN_OUTPUT_DIR"
mkdir -p "$TEMP_BUILD_DIR"
mkdir -p "$CLEAN_OUTPUT_DIR"

for xsd_file in "$XSD_SOURCE_DIR"/*_v*.xsd; do
    filename=$(basename "$xsd_file")

    is_common=false
    for common in "${COMMON_XSDS[@]}"; do
        if [[ "$filename" == "$common" ]]; then
            is_common=true
            break
        fi
    done
    if $is_common; then
        continue
    fi

    project_name=$(echo "$filename" | sed 's/_v.*//')

    echo "--------------------------------------------------------"
    echo "Processando: $filename -> Projeto: $project_name"

    project_dir="$TEMP_BUILD_DIR/$project_name"
    xsd_target_dir="$project_dir/src/main/resources/xsd"
    binding_target_dir="$project_dir/src/main/resources/binding"

    echo "Criando estrutura de diretorios em: $project_dir"
    mkdir -p "$xsd_target_dir"
    mkdir -p "$binding_target_dir"

    echo "Copiando arquivos..."
    cp "$POM_TEMPLATE" "$project_dir/pom.xml"
    cp "$BINDING_FILE_PATH" "$binding_target_dir/"
    cp "$xsd_file" "$xsd_target_dir/"

    echo "Copiando XSDs comuns..."
    for common_xsd in "${COMMON_XSDS[@]}"; do
        cp "$XSD_SOURCE_DIR/$common_xsd" "$xsd_target_dir/"
    done

    full_package_name="${PACKAGE_PREFIX}.${project_name}"
    echo "Gerando classes no pacote: $full_package_name"

    (
        cd "$project_dir" && mvn generate-sources -Ddynamic.package.name="$full_package_name"
    )

    #caso precise manter a estrtura de um projeto mesmo, comente essa parte
    echo "Copiando arquivos .java para o diretório de saida limpo..."
    final_dir="$CLEAN_OUTPUT_DIR/$project_name"
    mkdir -p "$final_dir"
    find "$project_dir/target/generated-sources" -type f -name "*.java" -exec cp {} "$final_dir/" \;
    echo "Geração e cópia para o projeto $project_name concluídas!"
done

echo "--------------------------------------------------------"
echo "Limpando diretório de build temporario: $TEMP_BUILD_DIR"
rm -rf "$TEMP_BUILD_DIR"
echo "=== Processo finalizado! ==="
echo "Todos os arquivos .java foram gerados em: $CLEAN_OUTPUT_DIR"