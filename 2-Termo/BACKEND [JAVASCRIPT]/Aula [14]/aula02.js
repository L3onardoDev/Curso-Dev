function Verificar(Nome, Quantidade) {
    if (Nome.trim() !== "" && Number.isInteger(Quantidade) && Quantidade >= 0) { console.log("Pode cadastrar");

    } else {
        console.log("Dados Invalidos");
    }
}

Verificar("Mouse", 4);
Verificar("Mouse", 0);
Verificar("Mouse", -1);
Verificar("", 4);
Verificar("     ", 4);
Verificar("Mouse", 2.5);