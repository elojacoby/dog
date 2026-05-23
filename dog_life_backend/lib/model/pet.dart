class Pet {
  String? id;
  String? nome;
  String? idade;
  String? especie;
  String? raca;
  String? fotoUrl;

  Pet({this.id, this.nome, this.idade, this.especie, this.raca, this.fotoUrl});

  factory Pet.fromFirebaseJson(Map<String, dynamic> json, String documentId) {
    final fields = json['fields'] ?? {};
    
    return Pet(
      id: documentId,
      nome: fields['nome']?['stringValue'] as String?,
      idade: fields['idade']?['stringValue'] as String?,
      especie: fields['especie']?['stringValue'] as String?,
      raca: fields['raca']?['stringValue'] as String?,
      fotoUrl: fields['fotoUrl']?['stringValue'] as String?,
    );
  }

  Map<String, dynamic> toFirebaseJson() {
    return {
      "fields": {
        if (nome != null) "nome": {"stringValue": nome},
        if (idade != null) "idade": {"stringValue": idade},
        if (especie != null) "especie": {"stringValue": especie},
        if (raca != null) "raca": {"stringValue": raca},
        if (fotoUrl != null) "fotoUrl": {"stringValue": fotoUrl},
      }
    };
  }
} 