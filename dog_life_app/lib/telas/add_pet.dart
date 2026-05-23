import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert'; 
import 'package:http/http.dart' as http; 

class AddPetPage extends StatefulWidget {
  const AddPetPage({super.key});

  @override
  State<AddPetPage> createState() => _AddPetPageState();
}

class _AddPetPageState extends State<AddPetPage> {
  final TextEditingController controllerNome = TextEditingController();
  final TextEditingController controllerIdade = TextEditingController();
  final TextEditingController controllerEspecie = TextEditingController();
  final TextEditingController controllerRaca = TextEditingController();

  PlatformFile? arquivoSelecionado;
  bool salvando = false;

  // Função para fazer Upload direto para o Firebase Storage via API REST
  Future<String?> fazerUploadDaFoto() async {
    if (arquivoSelecionado == null || arquivoSelecionado!.bytes == null) return null;

    // TODO: Substitua pelo ID do seu projeto Firebase
    const String seuProjectId = "dog-life-seu-projeto"; 
    final String nomeDoArquivo = "${DateTime.now().millisecondsSinceEpoch}_${arquivoSelecionado!.name}";
    
    final urlStorage = Uri.parse(
      "https://firebasestorage.googleapis.com/v1/b/$seuProjectId.appspot.com/o?uploadType=media&name=pets/$nomeDoArquivo"
    );

    try {
      final response = await http.post(
        urlStorage,
        headers: {
          'Content-Type': 'image/jpeg', // Adapte caso queira aceitar png flexível
        },
        body: arquivoSelecionado!.bytes,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String downloadToken = data['downloadTokens'] ?? '';
        // Constrói a URL pública final da imagem para salvar no Firestore
        final String urlPublica = 
          "https://firebasestorage.googleapis.com/v1/b/$seuProjectId.appspot.com/o/pets%2F$nomeDoArquivo?alt=media&token=$downloadToken";
        return urlPublica;
      }
      return null;
    } catch (e) {
      print("Erro no upload: $e");
      return null;
    }
  }

  Future<void> cadastrarPetNoBanco() async {
    setState(() { salvando = true; });

    // 1. Faz o upload da imagem primeiro (se houver uma selecionada)
    String? linkDaFoto;
    if (arquivoSelecionado != null) {
      linkDaFoto = await fazerUploadDaFoto();
    }

    final url = Uri.parse('http://localhost:8888/pets'); 

    try {
      // 2. Envia os dados textuais + o link gerado para o Conduit
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "nome": controllerNome.text,
          "idade": controllerIdade.text,
          "especie": controllerEspecie.text,
          "raca": controllerRaca.text,
          "fotoUrl": linkDaFoto, // Repassando a URL gerada
        }),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Sucesso ao cadastrar no banco!")),
          );
        }
        controllerNome.clear();
        controllerIdade.clear();
        controllerEspecie.clear();
        controllerRaca.clear();
        setState(() { arquivoSelecionado = null; });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erro do servidor: ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro na conexão: $e")),
        );
      }
    } finally {
      setState(() { salvando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 150),
        child: Column(
          children: [
            Image.asset('assets/images/teste.png', width: 250),
            const SizedBox(height: 30),
            Theme(
              data: Theme.of(context).copyWith(
                textTheme: Theme.of(context).textTheme.apply(fontFamily: 'Nunito'),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: controllerNome,
                    decoration: const InputDecoration(labelText: 'Nome do pet'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controllerIdade,
                    decoration: const InputDecoration(labelText: 'Idade'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controllerEspecie,
                    decoration: const InputDecoration(labelText: 'Espécie'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controllerRaca,
                    decoration: const InputDecoration(labelText: 'Raça'),
                  ),
                  const SizedBox(height: 20),
                  
                  // Seletor de Arquivos Modificado
                  ElevatedButton.icon(
                    onPressed: () async {
                      FilePickerResult? result = await FilePicker.platform.pickFiles(
                        type: FileType.image, // Filtra apenas para imagens
                      );
                      if (result != null) {
                        setState(() {
                          arquivoSelecionado = result.files.single;
                        });
                      }
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Adicionar arquivos'),
                  ),
                  
                  // Mostra o nome do arquivo na tela para o usuário ver se selecionou certo
                  if (arquivoSelecionado != null) ...[
                    const SizedBox(height: 5),
                    Text(
                      "Selecionado: ${arquivoSelecionado!.name}",
                      style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                    ),
                  ],

                  const SizedBox(height: 20),
                  
                  // Botão de Cadastrar com indicador de carregamento
                  salvando 
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: cadastrarPetNoBanco,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green, 
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Cadastrar Pet'),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}