const Item = {id: 1, nome: "Mouse", quantidade:4};
console.log(Item.nome);
const Materiais = [Item,
    {id: 2, nome: "Teclado", quantidade: 2}
];

console.log(Materiais[0].quantidade);
Materiais[1].quantidade = 5;
let Total = 0;
for (let i = 0; i < Materiais.length; i++) {
    console.log(Materiais[i].id, Materiais[i].nome, Materiais[i].quantidade);
    Total = Total + Materiais[i].quantidade;
}

console.log(`Total: ${Total}`);