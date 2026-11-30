use("erp_estoque");

db.produtos.insertMany([
  {
    sku: "SMART-X10",
    nome: "Smartphone X10",
    categoria: "Eletronicos",
    quantidade: 40,
    especificacoes: {
      tela: "6.5 polegadas OLED",
      processador: "8-Core 3.1GHz",
      ram: "8GB",
      armazenamento: "256GB",
      bateria: "5000mAh"
    }
  },
  {
    sku: "CAM-BASIC-M",
    nome: "Camiseta Basica",
    categoria: "Vestuario",
    quantidade: 150,
    especificacoes: {
      tamanho: "M",
      cor: "Preta",
      material: "Algodao"
    }
  }
]);

// Consulta simples para verificar os documentos inseridos
db.produtos.find();