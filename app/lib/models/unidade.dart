class Unidade {
  final int id;
  final String nome;
  final double? distancia;
  final int qtdServicos;
  final String bairro;

  Unidade({
    required this.id,
    required this.nome,
    required this.distancia,
    required this.qtdServicos,
    required this.bairro,
  });

  factory Unidade.fromJson(Map<String, dynamic> json) {
    return Unidade(
      id: json['id'],
      nome: json['nome'],
      distancia: json['distancia'],
      qtdServicos: json['qtd_servicos_ativos'],
      bairro: json['bairro'],
    );
  }
}
