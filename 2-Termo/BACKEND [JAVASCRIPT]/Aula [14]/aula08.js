const Input = require("prompt-sync")({sigint: true});
const Fs = require("node:fs");
const Arquivo = __dirname +  "/produtos.json";

if (!Fs.existsSync(Arquivo)) {
    Fs.writeFileSync(Arquivo, "[]", "utf8");
}

let Produtos;

try {
    const Texto = Fs.readFileSync(Arquivo, "utf8");
    Produtos = JSON.parse(Texto);
    if (!Array.isArray(Produtos)) {
        throw new Error("O arquivo precisa conter um array.")
    }
} catch(erro) {
    console.log("Nao foi possível ler produtos.json. Confira o arquivo.")
    process.exit(1);
}

function BuscarIndice(Produtos, Id) {
    for (let i = 0; i < Produtos.length; i++) {
        if (Produtos[i].Id === Id) {
            return i;
        }
    }
    return -1;
}

function CadastrarProduto(Id, Nome, Quantidade) {
    if (!Number.isInteger(Id) || Id <= 0) {
        console.log("O ID deve ser um inteiro positivo.");
        return;
    }
    if (Nome.trim() === "") {
        console.log("Preencha o nome.");
        return;
    }
    if (!Number.isInteger(Quantidade) || Quantidade < 0) {
        console.log("A quantidade deve ser um inteiro a partir de zero.");
        return;
    }
    if (BuscarIndice(Produtos, Id) !== -1) {
        console.log("Este ID ja foi cadastrado!");
        return;
    }
    const Produto = {
        Id: Id,
        nome: Nome.trim(),
        quantidade: Quantidade
    };
    Produtos.push(Produto);

    const TextoAtualizado = JSON.stringify(Produtos, null, 2);
    Fs.writeFileSync(Arquivo, TextoAtualizado, "utf8");
    console.log("Produto cadastrado e salvo no JSON.")
}

while (true) {
    console.log("\nCadastro De Produto");
    const Id = Number(Input("ID: (0 para sair)"));
    if (Id === 0) {
        console.log("Cadastro encerrado. Os dados estao salvos em produtos.json");
        break;
    }
    const Nome = Input("Nome:  ");
    const Quantidade = Number(Input("Quantidade:  "));
    CadastrarProduto(Id, Nome, Quantidade);
}