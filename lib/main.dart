import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as html;



void main() async {
  // 1. Garante a comunicação com o sistema nativo
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Tenta inicializar apenas se não houver NENHUM app ativo
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyAbH2Ipee_hyNSU33s6kCo1UG6xquK9TUY",
          appId: "1:820615980286:web:3211765e06acac32b2f1af",
          messagingSenderId: "820615980286",
          projectId: "norte-samambaia",
          storageBucket: "norte-samambaia.firebasestorage.app",
          measurementId: "G-71S27SRXK3",
        ),
      );
    }
  } catch (e) {
    // Se der erro de duplicado, ele ignora e segue em frente
    print("Firebase já estava inicializado: $e");
  }

  runApp(
    MaterialApp(
      home: const SplashScreenGerenciador(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF4A6DA7),
      ),
    ),
  );
}

class SplashScreenGerenciador extends StatefulWidget {
  const SplashScreenGerenciador({super.key});
  @override
  _SplashScreenGerenciadorState createState() => _SplashScreenGerenciadorState();
}

class _SplashScreenGerenciadorState extends State<SplashScreenGerenciador> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 7), () {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const TelaLogin()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A6DA7),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              'https://i.postimg.cc/KYpCgzvZ/JW-Logo.jpg', 
              width: 100,
              height: 100,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.language, size: 100, color: Colors.white);
              },
            ),
            
            const SizedBox(height: 20),
            const Text(" Congregação Norte Samambaia", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
          ],
        ),
      ),
    );
  }
}

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});
  @override
  _TelaLoginState createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _idController = TextEditingController();
 
  final _senhaController = TextEditingController();

  @override
  Widget build(BuildContext context) {
  return Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.account_circle, size: 80, color: Color(0xFF4A6DA7)),
          const SizedBox(height: 20),
          
          
          // ✅ 1. CAMPO ID (SIMPLES)
          TextField(
            controller: _idController, 
          decoration: InputDecoration(
  labelText: "E-mail ou ID do Irmão",
  border: OutlineInputBorder(),
  filled: true,
  fillColor: Colors.grey[50],
),),
          
          const SizedBox(height: 15),
          
          // ✅ 2. CAMPO SENHA (ADICIONE SE NÃO TIVER)
          TextField(
            controller: _senhaController,
            obscureText: true,
            decoration: InputDecoration(
  labelText: "Senha",
  border: OutlineInputBorder(),
  filled: true,
  fillColor: Colors.grey[50],
  suffixIcon: Icon(Icons.visibility_off, color: Color(0xFF4A6DA7)),
),
          ),
          
          const SizedBox(height: 30),
          
          // ✅ 3. BOTÃO ENTRAR (AQUI VAI O onPressed)
          ElevatedButton(
            style: ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF4A6DA7),
  foregroundColor: Colors.white,
  minimumSize: const Size(double.infinity, 50),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  ),
),
            // ✅ onPressed NO LUGAR CORRETO
            onPressed: () async {
              final id = _idController.text.trim();
              final senha = _senhaController.text;
              
              // ADMIN
              if (id.toLowerCase().contains("admin")) {
                if (senha == "SenhaAdmin2024!") {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PainelAdmin()));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Senha do admin incorreta!")),
                  );
                }
                return;
              }
              
              // USUÁRIO COMUM
              try {
                final userDoc = await FirebaseFirestore.instance
                    .collection('usuarios')
                    .where('id_irmao', isEqualTo: id)
                    .limit(1)
                    .get();
                
                if (userDoc.docs.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Irmão não encontrado!")),
                  );
                  return;
                }
                
                final userData = userDoc.docs.first.data() as Map<String, dynamic>? ?? {};
final senhaSalva = userData['senha']?.toString() ?? '';
                
                if (senha == senhaSalva) {
 // ✅ ADICIONE ESTES 3 PRINTS PARA DEBUG
  print("==================================");
  print("✅ LOGIN BEM-SUCEDIDO");
  print("📛 Nome no banco: ${userData['nome']}");
  print("🔑 id_irmao no banco: ${userData['id_irmao']}");
  print("🆔 Document ID: ${userDoc.docs.first.id}");
  print("==================================");





  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('usuario_id', userDoc.docs.first.id);
  await prefs.setString('usuario_id_irmao', id);  // ex: "Adimar7563"
  await prefs.setString('usuario_nome', userData['nome'] ?? 'Irmão');
  
  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PainelUsuario()));
} else {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Senha incorreta!")),
  );
}
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Erro: $e")),
                );
              }
            },
            child: const Text("ENTRAR"),
          ),
        ],
      ),
    ),
  );
}}


class PainelAdmin extends StatefulWidget {
  const PainelAdmin({super.key});
 
 
  @override
  _PainelAdminState createState() => _PainelAdminState();
}

class _PainelAdminState extends State<PainelAdmin> {
  int semanaAtiva = 0;
  
  
 late List<String> nomesSemanas;
 late TextEditingController _ctrlMesAtivo;
 bool _carregandoSemanas = true;

  void _debugVerificarMetodos() {
    print("✅ Métodos disponíveis na classe:");
    print("   - _obterTipoParte: ${_obterTipoParte != null}");
    print("   - _criarDesignacaoParaIrmaoComVerificacao: ${_criarDesignacaoParaIrmaoComVerificacao != null}");
    print("   - _removerDesignacaoEspecifica: ${_removerDesignacaoEspecifica != null}");
    print("   - _removerDesignacoesDeCamposLimpos: ${_removerDesignacoesDeCamposLimpos != null}");
  }

  
  
  final TextEditingController _meioPres = TextEditingController();
  final TextEditingController _meioOraIni = TextEditingController();
  final TextEditingController _meioTesourosPalavra = TextEditingController();
  final TextEditingController _meioJoiasEspirituais = TextEditingController();
  final TextEditingController _meioLeituraBiblia = TextEditingController();
  final TextEditingController _meioIniciandoConversas = TextEditingController();
  final TextEditingController _meioCultivandoInteresse = TextEditingController();
  final TextEditingController _meioFazendoDiscipulos = TextEditingController();
  final TextEditingController _meioCanticoMeio = TextEditingController();
  final TextEditingController _meioDiscurso = TextEditingController();
  final TextEditingController _meioNecessidadesLocais = TextEditingController();
  final TextEditingController _meioEstudoBiblico = TextEditingController();
  final TextEditingController _meioDirigenteEstudo = TextEditingController();
  final TextEditingController _meioLeitorEstudo = TextEditingController();
  final TextEditingController _meioComentariosFinais = TextEditingController();
  final TextEditingController _meioCanticoFim = TextEditingController();
  final TextEditingController _meioOraFim = TextEditingController();

  final TextEditingController _fimPres = TextEditingController();
  final TextEditingController _fimCan = TextEditingController();
  final TextEditingController _fimDis = TextEditingController();
  final TextEditingController _fimOra = TextEditingController();
  final TextEditingController _fimCon = TextEditingController();
  final TextEditingController _fimSen = TextEditingController();
  final TextEditingController _fimDir = TextEditingController();
  final TextEditingController _fimLei = TextEditingController();

  final TextEditingController _responsavelLimpezaApp = TextEditingController();
  final TextEditingController _limpG1Coord = TextEditingController();
  final TextEditingController _limpG1Ajud = TextEditingController();
// MÉTODO AUXILIAR para mapear nomes dos campos
// MÉTODO AUXILIAR para mapear nomes dos campos
String _obterTipoParte(String nomeCampo) {
  final mapeamento = {
    'meio_pres': 'Presidente',
    'meio_ora_ini': 'Oração Inicial',
    'meio_tesouros_palavra': 'Tesouros da Palavra',
    'meio_joias_espirituais': 'Joias Espirituais',
    'meio_leitura_biblia': 'Leitura da Bíblia',
    'meio_iniciando_conversas': 'Iniciando Conversas',
    'meio_cultivando_interesse': 'Cultivando Interesse',
    'meio_fazendo_discipulos': 'Fazendo Discípulos',
    'meio_cantico_meio': 'Cântico',
    'meio_discurso': 'Discurso',
    'meio_necessidades_locais': 'Necessidades Locais',
    'meio_estudo_biblico': 'Estudo Bíblico',
    'meio_dirigente_estudo': 'Dirigente do Estudo',
    'meio_leitor_estudo': 'Leitor do Estudo',
    'meio_comentarios_finais': 'Comentários Finais',
    'meio_cantico_fim': 'Cântico Final',
    'meio_ora_fim': 'Oração Final',
    'fim_pres': 'Presidente (Fim de Semana)',
    'fim_can': 'Cântico',
    'fim_dis': 'Discurso Público',
    'fim_ora': 'Orador',
    'fim_con': 'Congregação',
    'fim_sen': 'Tema da Sentinela',
    'fim_dir': 'Dirigente da Sentinela',
    'fim_lei': 'Leitor da Sentinela',
  };
  
  return mapeamento[nomeCampo] ?? nomeCampo;
}

// ============ MÉTODO DE REMOÇÃO ESPECÍFICA ============
Future<void> _removerDesignacaoEspecifica(String tipoParte, String semana) async {
  try {
    print("🗑️ Tentando remover: $tipoParte na semana $semana");
    final snapshot = await FirebaseFirestore.instance
        .collection('designacoes')
        .where('tipo_parte', isEqualTo: tipoParte)
        .where('semana', isEqualTo: semana)
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("🗑️ $tipoParte removido!"), backgroundColor: Colors.red),
    );
  } catch (e) {
    print("❌ Erro ao remover: $e");
  }
}

// ============ MÉTODO DE REMOÇÃO DE CAMPOS LIMPOS ============
Future<void> _removerDesignacoesDeCamposLimpos() async {
  final semana = nomesSemanas[semanaAtiva];
  print("🔄 Verificando campos limpos para: $semana");
  
  try {
    final snapshotAtual = await FirebaseFirestore.instance
        .collection('programacao')
        .doc(semana)
        .get();
    
    if (!snapshotAtual.exists) {
      print("   ℹ️  Semana não tem programação salva ainda");
      return;
    }
    
    final dadosAtuais = snapshotAtual.data() as Map<String, dynamic>;
    
    final Map<String, TextEditingController> camposMap = {
      'meio_pres': _meioPres,
      'meio_ora_ini': _meioOraIni,
      'meio_tesouros_palavra': _meioTesourosPalavra,
      'meio_joias_espirituais': _meioJoiasEspirituais,
      'meio_leitura_biblia': _meioLeituraBiblia,
      'meio_iniciando_conversas': _meioIniciandoConversas,
      'meio_cultivando_interesse': _meioCultivandoInteresse,
      'meio_fazendo_discipulos': _meioFazendoDiscipulos,
      'meio_cantico_meio': _meioCanticoMeio,
      'meio_discurso': _meioDiscurso,
      'meio_necessidades_locais': _meioNecessidadesLocais,
      'meio_estudo_biblico': _meioEstudoBiblico,
      'meio_dirigente_estudo': _meioDirigenteEstudo,
      'meio_leitor_estudo': _meioLeitorEstudo,
      'meio_comentarios_finais': _meioComentariosFinais,
      'meio_cantico_fim': _meioCanticoFim,
      'meio_ora_fim': _meioOraFim,
      'fim_pres': _fimPres,
      'fim_can': _fimCan,
      'fim_dis': _fimDis,
      'fim_ora': _fimOra,
      'fim_con': _fimCon,
      'fim_sen': _fimSen,
      'fim_dir': _fimDir,
      'fim_lei': _fimLei,
    };
    
    int removidas = 0;
    
    for (var entry in camposMap.entries) {
      final nomeCampo = entry.key;
      final controller = entry.value;
      
      final nomeNoFirestore = dadosAtuais[nomeCampo]?.toString() ?? '';
      final nomeNoCampo = controller.text.trim();
      
      if (nomeNoFirestore.isNotEmpty && 
          nomeNoFirestore != "---" && 
          (nomeNoCampo.isEmpty || nomeNoCampo == "---" || nomeNoCampo != nomeNoFirestore)) {
        
        final tipoParte = _obterTipoParte(nomeCampo);
        print("   📝 Campo '$nomeCampo' mudou: '$nomeNoFirestore' → '$nomeNoCampo'");
        
        await _removerDesignacaoEspecifica(nomeNoFirestore, tipoParte,);
        removidas++;
      }
    }
    
    print("✅ $removidas designações removidas");
    
  } catch (e) {
    print("❌ Erro ao verificar campos limpos: $e");
  }
}

// ============ MÉTODO DE CRIAÇÃO COM VERIFICAÇÃO ============
Future<void> _criarDesignacaoParaIrmaoComVerificacao(
  String nomeIrmao, 
  String tipoParte,
  String semana,
) async {
  if (nomeIrmao.isEmpty || nomeIrmao == "---") return;
  
  print("   🔍 Verificando: $nomeIrmao - $tipoParte");
  
  try {
    // 1. Busca o ID do irmão para garantir que ele existe
    final usuariosSnapshot = await FirebaseFirestore.instance
        .collection('usuarios')
        .where('nome', isEqualTo: nomeIrmao)
        .limit(1)
        .get();
    
    if (usuariosSnapshot.docs.isEmpty) {
      print("   ⚠️  Irmão não encontrado: $nomeIrmao");
      return;
    }
    
    final idIrmao = usuariosSnapshot.docs.first.data()['id_irmao'] ?? '';

    // 2. Criamos um ID ÚNICO para a designação (Nome + Tipo da Parte + Semana)
    // Isso impede que uma parte de "Presidente" apague a de "Discurso"
    String idDesignacao = "${nomeIrmao}_${tipoParte}_${semana}".replaceAll(' ', '_').replaceAll('/', '-');

    // 3. Salvamos usando .set com merge
    await FirebaseFirestore.instance
        .collection('designacoes')
        .doc(idDesignacao) 
        .set({
      'id_irmao': idIrmao,
      'nome': nomeIrmao,
      'tipo_parte': tipoParte,
      'semana': semana,
      'data_criacao': FieldValue.serverTimestamp(),
      'status': 'pendente',
    }, SetOptions(merge: true));

    print("   ✅ SUCESSO: $nomeIrmao agendado como $tipoParte na semana $semana");
    
  } catch (e) {
    print("   ❌ Erro ao criar designação: $e");
  }
}
  

   @override
  void initState() {
    super.initState();
    _ctrlMesAtivo = TextEditingController(); // Adiciona esta linha
    _debugVerificarMetodos();
    _carregarSemanasDoFirebase(); // Troca _carregarDadosDaSemana por este
  }

    // ADICIONE ESTE NOVO MÉTODO LOGO APÓS O initState():
  Future<void> _carregarSemanasDoFirebase() async {
    
    
    
    
    
    
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('config_meses')
          .doc('mes_atual')
          .get();
      
      if (snapshot.exists) {
        final dados = snapshot.data() as Map<String, dynamic>;
        setState(() {
          nomesSemanas = List<String>.from(dados['semanas'] ?? []);
          _ctrlMesAtivo.text = dados['mes'] ?? 'Fevereiro 2026';
          semanaAtiva = 0; // Sempre começa na primeira semana
        });
        
        // Agora carrega os dados da semana
        _carregarDadosDaSemana();
      } else {
        // Se não existir, use valores padrão
        setState(() {
          nomesSemanas = ["02-08 Fev", "09-15 Fev", "16-22 Fev", "23-29 Fev"];
          _ctrlMesAtivo.text = "Fevereiro 2026";
          _carregandoSemanas = false;
        });
      }
    } catch (e) {
      print("Erro ao carregar semanas: $e");
      // Valores de fallback
      setState(() {
        nomesSemanas = ["02-08 Fev", "09-15 Fev", "16-22 Fev", "23-29 Fev"];
        _ctrlMesAtivo.text = "Fevereiro 2026";
        _carregandoSemanas = false;
      });
    }
  }

  void _carregarDadosDaSemana() async {

    String _obterTipoParte(String chave) {
    const nomes = {
      'meio_pres': 'Presidente',
      'meio_ora_ini': 'Oração Inicial',
      'meio_leitura_biblia': 'Leitura da Bíblia',
      'meio_dirigente_estudo': 'Dirigente do Estudo',
      'meio_leitor_estudo': 'Leitor do Estudo',
      'fim_pres': 'Presidente (FDS)',
      'fim_ora': 'Oração (FDS)',
      'fim_dir': 'Dirigente da Sentinela',
      'fim_lei': 'Leitor da Sentinela',
    };
    return nomes[chave] ?? chave;
  }

 

  // Cria ou atualiza a designação no banco
  Future<void> _criarDesignacaoParaIrmaoComVerificacao(String nomeIrmao, String tipoParte, String semana) async {
    if (nomeIrmao.isEmpty || nomeIrmao == "---") return;
    try {
      final usuariosSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('nome', isEqualTo: nomeIrmao)
          .limit(1)
          .get();
      
      if (usuariosSnapshot.docs.isEmpty) return;
      final idIrmao = usuariosSnapshot.docs.first.data()['id_irmao'] ?? '';

      // ID Único para não sobrepor partes diferentes na mesma semana
      String idDoc = "${nomeIrmao}_${tipoParte}_${semana}".replaceAll(' ', '_').replaceAll('/', '-');

      await FirebaseFirestore.instance.collection('designacoes').doc(idDoc).set({
        'id_irmao': idIrmao,
        'nome': nomeIrmao,
        'tipo_parte': tipoParte,
        'semana': semana,
        'data_designacao': FieldValue.serverTimestamp(),
        'status': 'pendente',
      }, SetOptions(merge: true));
    } catch (e) {
      print("Erro ao criar: $e");
    }
  }

// Verificação de segurança
    if (nomesSemanas.isEmpty) {
      print("⚠️ Lista de semanas está vazia");
      setState(() => _carregandoSemanas = false);
      return;
    }
    
    if (semanaAtiva >= nomesSemanas.length) {
      print("⚠️ Índice da semana inválido: $semanaAtiva (máx: ${nomesSemanas.length - 1})");
      setState(() => _carregandoSemanas = false);
      return;
    }
    
    try {
      final semana = nomesSemanas[semanaAtiva];
      print("📡 Carregando dados da semana: $semana");
      
      final snapshot = await FirebaseFirestore.instance
          .collection('programacao')
          .doc(semana)
          .get();
      
      if (snapshot.exists) {
        final d = snapshot.data() as Map<String, dynamic>;
        // Atualiza apenas os controllers - NÃO chame setState aqui dentro
        _meioPres.text = d['meio_pres'] ?? '';
        _meioOraIni.text = d['meio_ora_ini'] ?? '';
        _meioTesourosPalavra.text = d['meio_tesouros_palavra'] ?? '';
        _meioJoiasEspirituais.text = d['meio_joias_espirituais'] ?? '';
        _meioLeituraBiblia.text = d['meio_leitura_biblia'] ?? '';
        _meioIniciandoConversas.text = d['meio_iniciando_conversas'] ?? '';
        _meioCultivandoInteresse.text = d['meio_cultivando_interesse'] ?? '';
        _meioFazendoDiscipulos.text = d['meio_fazendo_discipulos'] ?? '';
        _meioCanticoMeio.text = d['meio_cantico_meio'] ?? '';
        _meioDiscurso.text = d['meio_discurso'] ?? '';
        _meioNecessidadesLocais.text = d['meio_necessidades_locais'] ?? '';
        _meioEstudoBiblico.text = d['meio_estudo_biblio'] ?? '';
        _meioDirigenteEstudo.text = d['meio_dirigente_estudo'] ?? '';
        _meioLeitorEstudo.text = d['meio_leitor_estudo'] ?? '';
        _meioComentariosFinais.text = d['meio_comentarios_finais'] ?? '';
        _meioCanticoFim.text = d['meio_cantico_fim'] ?? '';
        _meioOraFim.text = d['meio_ora_fim'] ?? '';
        _fimPres.text = d['fim_pres'] ?? '';
        _fimCan.text = d['fim_can'] ?? '';
        _fimDis.text = d['fim_dis'] ?? '';
        _fimOra.text = d['fim_ora'] ?? '';
        _fimCon.text = d['fim_con'] ?? '';
        _fimSen.text = d['fim_sen'] ?? '';
        _fimDir.text = d['fim_dir'] ?? '';
        _fimLei.text = d['fim_lei'] ?? '';
        _responsavelLimpezaApp.text = d['responsavelLimpeza'] ?? '';
        
        print("✅ Dados carregados com sucesso");
      } else {
        print("ℹ️ Nenhum dado salvo para esta semana");
        _limparTodosCampos();
      }
    } catch (e) {
      print("❌ Erro ao carregar dados: $e");
    } finally {
      // SEMPRE define como false no final
      setState(() => _carregandoSemanas = false);
    }
  }

        void _limparTodosCampos() {
    setState(() {
     _meioPres.clear(); _meioOraIni.clear(); _meioTesourosPalavra.clear();
    _meioJoiasEspirituais.clear(); _meioLeituraBiblia.clear(); _meioIniciandoConversas.clear();
    _meioCultivandoInteresse.clear(); _meioFazendoDiscipulos.clear(); _meioCanticoMeio.clear();
    _meioDiscurso.clear(); _meioNecessidadesLocais.clear(); _meioEstudoBiblico.clear();
    _meioDirigenteEstudo.clear(); _meioLeitorEstudo.clear(); _meioComentariosFinais.clear();
    _meioCanticoFim.clear(); _meioOraFim.clear();
    _fimPres.clear(); _fimCan.clear(); _fimDis.clear(); _fimOra.clear();
    _fimCon.clear(); _fimSen.clear(); _fimDir.clear(); _fimLei.clear();
    _responsavelLimpezaApp.clear();
    });
  }

  Future<void> _criarDesignacaoParaIrmao(
    String nomeIrmao, 
    String tipoParte,
    String semana,
  ) async {
    if (nomeIrmao.isEmpty || nomeIrmao == "---") return;
    
    try {
      final usuariosSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('nome', isEqualTo: nomeIrmao)
          .limit(1)
          .get();
      
      if (usuariosSnapshot.docs.isEmpty) return;
      
      final usuario = usuariosSnapshot.docs.first;
      final usuarioData = usuario.data();
      
      await FirebaseFirestore.instance.collection('designacoes').add({
        'id_usuario': usuario.id,
        'id_irmao': usuarioData['id_irmao'],
        'nome_irmao': nomeIrmao,
        'tipo_parte': tipoParte,
        'semana': semana,
        'data_designacao': FieldValue.serverTimestamp(),
        'status': 'pendente',
        'lida': false,
        'notificada_push': false,
        'plataforma': 'android',
      });
      
    } catch (e) {
      print("Erro designacao: $e");
    }
  }

  Future<void> _salvarApenasMeioSemana() async {

    
  final semana = nomesSemanas[semanaAtiva];
  
  // O uso do SET com MERGE garante que o documento seja criado se não existir
  // e que NÃO apague os dados do fim de semana ou limpeza
  await FirebaseFirestore.instance.collection('programacao').doc(semana).set({
    'meio_pres': _meioPres.text,
    'meio_ora_ini': _meioOraIni.text,
    'meio_tesouros_palavra': _meioTesourosPalavra.text,
    'meio_joias_espirituais': _meioJoiasEspirituais.text,
    'meio_leitura_biblia': _meioLeituraBiblia.text,
    'meio_iniciando_conversas': _meioIniciandoConversas.text,
    'meio_cultivando_interesse': _meioCultivandoInteresse.text,
    'meio_fazendo_discipulos': _meioFazendoDiscipulos.text,
    'meio_cantico_meio': _meioCanticoMeio.text,
    'meio_discurso': _meioDiscurso.text,
    'meio_necessidades_locais': _meioNecessidadesLocais.text,
    'meio_estudo_biblico': _meioEstudoBiblico.text,
    'meio_dirigente_estudo': _meioDirigenteEstudo.text,
    'meio_leitor_estudo': _meioLeitorEstudo.text,
    'meio_comentarios_finais': _meioComentariosFinais.text,
    'meio_cantico_fim': _meioCanticoFim.text,
    'meio_ora_fim': _meioOraFim.text,
  }, SetOptions(merge: true));

  final Map<String, TextEditingController> camposMeio = {
    'meio_pres': _meioPres, 'meio_ora_ini': _meioOraIni, 'meio_leitura_biblia': _meioLeituraBiblia,
    'meio_dirigente_estudo': _meioDirigenteEstudo, 'meio_leitor_estudo': _meioLeitorEstudo,
  };

 for (var entry in camposMeio.entries) {
    final nome = entry.value.text.trim();
    final tipo = _obterTipoParte(entry.key);

    if (nome.isNotEmpty && nome != "---") {
      await _criarDesignacaoParaIrmaoComVerificacao(nome, tipo, semana);
    } else {
      // Aqui passamos os 3 argumentos: o nome antigo (se soubermos) ou limpamos pelo tipo/semana
      // Para garantir a limpeza total de campos vazios:
      await _removerDesignacaoEspecifica(tipo, semana);
    }
  }
  
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("✅ Meio de Semana salvo!"), backgroundColor: Colors.blue),
  );
}

  Future<void> _salvarApenasFimSemana() async {
  final semana = nomesSemanas[semanaAtiva];

  try {
    // Trocado .update por .set com merge: true
    await FirebaseFirestore.instance.collection('programacao').doc(semana).set({
      'fim_pres': _fimPres.text,
      'fim_can': _fimCan.text,
      'fim_dis': _fimDis.text,
      'fim_ora': _fimOra.text,
      'fim_con': _fimCon.text,
      'fim_sen': _fimSen.text,
      'fim_dir': _fimDir.text,
      'fim_lei': _fimLei.text,
    }, SetOptions(merge: true));

    final Map<String, TextEditingController> camposFim = {
      'fim_pres': _fimPres, 'fim_ora': _fimOra, 'fim_dir': _fimDir, 'fim_lei': _fimLei,
    };

    for (var entry in camposFim.entries) {
    final nome = entry.value.text.trim();
    final tipo = _obterTipoParte(entry.key);

    if (nome.isNotEmpty && nome != "---") {
      await _criarDesignacaoParaIrmaoComVerificacao(nome, tipo, semana);
    } else {
      await _removerDesignacaoEspecifica(nome, tipo,);
    }
  }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Fim de Semana salvo!"), backgroundColor: Colors.orange),
    );
  } catch (e) {
    print("Erro ao salvar fim de semana: $e");
  }
}
 
 Future<void> _salvarApenasLimpeza() async {
  final semana = nomesSemanas[semanaAtiva];
  print("🧹 Salvando apenas Limpeza para: $semana");

  try {
    // Usamos UPDATE para garantir que NÃO mexe nos nomes dos oradores/presidentes
    await FirebaseFirestore.instance.collection('programacao').doc(semana).update({
      'responsavelLimpeza': _responsavelLimpezaApp.text,
      'limp_g1_coord': _limpG1Coord.text,
      'limp_g1_ajud': _limpG1Ajud.text,
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Agendamento da limpeza salvo!"), backgroundColor: Colors.green),
    );
  } catch (e) {
    // Se o documento não existir no Firestore, o update falha. Então criamos com merge.
    await FirebaseFirestore.instance.collection('programacao').doc(semana).set({
      'responsavelLimpeza': _responsavelLimpezaApp.text,
      'limp_g1_coord': _limpG1Coord.text,
      'limp_g1_ajud': _limpG1Ajud.text,
    }, SetOptions(merge: true));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Agendamento da limpeza criado!")),
    );
  }
}
 

 Future<void> _salvarConfiguracaoExibicao() async {
  print("⚙️ Salvando configurações de exibição...");
  try {
    // Salva apenas o mês e a semana ativa na coleção de configurações
    await FirebaseFirestore.instance.collection('configuracoes').doc('geral').set({
      'mesAtivo': _ctrlMesAtivo.text,
      'semanaAtiva': nomesSemanas[semanaAtiva],
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("✅ Configurações de exibição salvas!"), 
        backgroundColor: Colors.blue
      ),
    );
  } catch (e) {
    print("❌ Erro ao salvar configurações: $e");
  }
}
  
  @override
  Widget build(BuildContext context) {


if (_carregandoSemanas) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("PAINEL DO ADMINISTRADOR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.red[800],
          centerTitle: true,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text("Carregando semanas...", style: TextStyle(fontSize: 16)),
            ],
          ),
        ),
      );
    }





    return Scaffold(
      appBar: AppBar(
        title: const Text("PAINEL DO ADMINISTRADOR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red[800],
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            height: 65,
            color: Colors.red[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) {
  return Expanded(
    child: GestureDetector(
      onTap: () {
        setState(() => semanaAtiva = index);
        _carregarDadosDaSemana();
      },
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // Adiciona a divisória lateral (exceto na última aba)
          border: Border(
            right: BorderSide(
              color: index < 3 ? Colors.grey[300]! : Colors.transparent, 
              width: 1,
            ),
            // Mantém a sua linha vermelha indicadora na base
            bottom: BorderSide(
              color: semanaAtiva == index ? Colors.red : Colors.transparent,
              width: 3,
            ),
          ),
          // Cor de fundo leve para as abas não ativas, destacando a ativa
          color: semanaAtiva == index ? Colors.white : Colors.red[50],
        ),
        child: Text(
         // O .replaceAll remove as aspas duplas e simples se existirem no texto
  nomesSemanas[index].replaceAll('"', '').replaceAll("'", ""), 
  textAlign: TextAlign.center,
  style: TextStyle(
    fontSize: 11,
    fontWeight: semanaAtiva == index ? FontWeight.bold : FontWeight.normal,
    color: semanaAtiva == index ? Colors.red : Colors.grey[700],
  ),
),
      ),
    ),
  );
}),
            ),
          ),
          Expanded(
            child: ListView(
  padding: const EdgeInsets.all(16),
  children: [
    _subTitulo("CONFIGURAÇÃO DE EXIBIÇÃO"),
    Row(
      children: [
        Expanded(child: _campoAdmin("Mês Ativo", _ctrlMesAtivo, Colors.black)),
        Expanded(child: _campoAdmin("Texto da Aba", TextEditingController(text: nomesSemanas[semanaAtiva]), Colors.black, readOnly: true)),
      ],
    ),
    const SizedBox(height: 20),
    
   _subTitulo("MEIO DE SEMANA"),
_campoAdmin("Presidente", _meioPres, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Presidente", nomesSemanas[semanaAtiva])),
_campoAdmin("Oração Inicial", _meioOraIni, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Oração Inicial", nomesSemanas[semanaAtiva])),
_campoAdmin("Tesouros da Palavra", _meioTesourosPalavra, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Tesouros da Palavra", nomesSemanas[semanaAtiva])),
_campoAdmin("Joias Espirituais", _meioJoiasEspirituais, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Joias Espirituais", nomesSemanas[semanaAtiva])),
_campoAdmin("Leitura da Bíblia", _meioLeituraBiblia, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Leitura da Bíblia", nomesSemanas[semanaAtiva])),
_campoAdmin("Iniciando Conversas", _meioIniciandoConversas, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Iniciando Conversas", nomesSemanas[semanaAtiva])),
_campoAdmin("Cultivando Interesse", _meioCultivandoInteresse, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Cultivando Interesse", nomesSemanas[semanaAtiva])),
_campoAdmin("Fazendo Discípulos", _meioFazendoDiscipulos, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Fazendo Discípulos", nomesSemanas[semanaAtiva])),
_campoAdmin("Cântico", _meioCanticoMeio, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Cântico", nomesSemanas[semanaAtiva])),
_campoAdmin("Discurso", _meioDiscurso, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Discurso", nomesSemanas[semanaAtiva])),
_campoAdmin("Necessidades Locais", _meioNecessidadesLocais, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Necessidades Locais", nomesSemanas[semanaAtiva])),
_campoAdmin("Estudo Bíblico", _meioEstudoBiblico, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Estudo Bíblico", nomesSemanas[semanaAtiva])),
_campoAdmin("Dirigente do Estudo", _meioDirigenteEstudo, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Dirigente do Estudo", nomesSemanas[semanaAtiva])),
_campoAdmin("Leitor do Estudo", _meioLeitorEstudo, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Leitor do Estudo", nomesSemanas[semanaAtiva])),
_campoAdmin("Comentários Finais", _meioComentariosFinais, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Comentários Finais", nomesSemanas[semanaAtiva])),
_campoAdmin("Cântico Final", _meioCanticoFim, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Cântico Final", nomesSemanas[semanaAtiva])),
_campoAdmin("Oração Final", _meioOraFim, Colors.blue[900]!, onDelete: () => _removerDesignacaoEspecifica("Oração Final", nomesSemanas[semanaAtiva])),
    
    const SizedBox(height: 20),
    
    _subTitulo("FIM DE SEMANA"),
_campoAdmin("Presidente (FDS)", _fimPres, Colors.orange[900]!, onDelete: () => _removerDesignacaoEspecifica("Presidente (FDS)", nomesSemanas[semanaAtiva])),
_campoAdmin("Cântico N°", _fimCan, Colors.orange[900]!, onDelete: () => _removerDesignacaoEspecifica("Cântico", nomesSemanas[semanaAtiva])),
_campoAdmin("Tema do Discurso", _fimDis, Colors.orange[900]!, onDelete: () => _removerDesignacaoEspecifica("Discurso Público", nomesSemanas[semanaAtiva])),
_campoAdmin("Orador", _fimOra, Colors.orange[900]!, onDelete: () => _removerDesignacaoEspecifica("Orador", nomesSemanas[semanaAtiva])),
_campoAdmin("Congregação", _fimCon, Colors.orange[900]!, onDelete: () => _removerDesignacaoEspecifica("Congregação", nomesSemanas[semanaAtiva])),
_campoAdmin("Tema da Sentinela", _fimSen, Colors.orange[900]!, onDelete: () => _removerDesignacaoEspecifica("Tema da Sentinela", nomesSemanas[semanaAtiva])),
_campoAdmin("Dirigente da Sentinela", _fimDir, Colors.orange[900]!, onDelete: () => _removerDesignacaoEspecifica("Dirigente da Sentinela", nomesSemanas[semanaAtiva])),
_campoAdmin("Leitor da Sentinela", _fimLei, Colors.orange[900]!, onDelete: () => _removerDesignacaoEspecifica("Leitor da Sentinela", nomesSemanas[semanaAtiva])),
    
    const SizedBox(height: 20),
    _subTitulo("LIMPEZA E EQUIPES (IDs)"),
    _campoAdmin("Responsável Limpeza", _responsavelLimpezaApp, Colors.green[700]!),
    Card(
      color: Colors.yellow[50],
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            _campoAdmin("Coordenador", _limpG1Coord, Colors.black),
            _campoAdmin("IDs Ajudantes", _limpG1Ajud, Colors.red[900]!),
          ],
        ),
      ),
    ),
    const SizedBox(height: 30),
                _subTitulo("AÇÕES DO ADMINISTRADOR"),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey[200]),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
  await _salvarApenasMeioSemana();  // ← ✅ SALVA APENAS MEIO
  _notificarAcao("Meio de Semana", const Color(0xFF1A237E));
},
                              style: ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF1A237E),
  foregroundColor: Colors.white,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero), // ← ADICIONE ESTA LINHA
),

                              child: const Text("NOTIFICAR\nMEIO SEMANA", textAlign: TextAlign.center, style: TextStyle(fontSize: 11)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
  await _salvarApenasFimSemana();   // ← ✅ SALVA APENAS FIM
  _notificarAcao("Fim de Semana", const Color(0xFFE65100));
},
                              
                              
                              
                              
                              style: ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFFE65100),
  foregroundColor: Colors.white,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero), // ← ADICIONE ESTA LINHA
),
                              child: const Text("NOTIFICAR\nFIM SEMANA", textAlign: TextAlign.center, style: TextStyle(fontSize: 11)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.alarm_on),
                        label: const Text("SALVAR AGENDAMENTO DA LIMPEZA"),
                        onPressed: () async {
                          await _salvarApenasLimpeza();
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Limpeza salva.")));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[800],
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                      
                      
                      const SizedBox(height: 10),
                      // BOTÃO SIMPLES SEM ÍCONE
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context, 
                            MaterialPageRoute(builder: (context) => const TelaConfigurarSemanas())
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade800,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                        child: const Text("CONFIGURAR SEMANAS DO MÊS"),
                      ),
                      
      
                      
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const TelaCadastroUsuarios()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey[800],
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                        child: const Text("GERIR USUÁRIOS / CADASTRO"),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.exit_to_app),
                        label: const Text("SAIR DO APLICATIVO"),
                        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const TelaLogin())),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _notificarAcao(String tipo, Color cor) {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Notificações de $tipo enviadas!"), backgroundColor: cor));
  }

  Widget _subTitulo(String t) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 5),
    child: Text(
      t,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.grey[800],
        fontSize: 13,
      ),
      textAlign: TextAlign.center, // ← ADICIONE ESTA LINHA
    ),
  );
}

Widget _campoAdmin(String label, TextEditingController controller, Color color, {bool readOnly = false, VoidCallback? onDelete}) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(), style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
                TextField(
                  controller: controller,
                  readOnly: readOnly,
                  decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                ),
              ],
            ),
          ),
          if (onDelete != null && !readOnly)
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Colors.red),
              onPressed: () {
                setState(() => controller.clear());
                onDelete();
              },
            ),
        ],
      ),
    ),
  );
}
}
class PainelUsuario extends StatelessWidget {
  const PainelUsuario({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('configuracoes').doc('geral').snapshots(),
      
      builder: (context, snapshotGeral) {
        if (!snapshotGeral.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        var config = snapshotGeral.data!.data() as Map<String, dynamic>?;
        String semanaAtiva = config?['semanaAtiva'] ?? "05-11 Jan";

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('programacao').doc(semanaAtiva).snapshots(),
          builder: (context, snapshotProg) {
            if (!snapshotProg.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
            var d = snapshotProg.data!.data() as Map<String, dynamic>?;

            return Scaffold(
              appBar: AppBar(
                title: Text("Reuniões Norte Samambaia - ${config?['mesAtivo'] ?? ''}", style: const TextStyle(fontSize: 15, color: Colors.white)),
                backgroundColor: const Color(0xFF4A6DA7),
                centerTitle: true,
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      
                      
                    Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    

      FutureBuilder<String?>(
  future: _obterFotoUrl(),
  builder: (context, snapshot) {
    final fotoUrl = snapshot.data;
    
    return CircleAvatar(
      radius: 25,
      backgroundColor: fotoUrl != null ? Colors.transparent : Color(0xFF4A6DA7),
      backgroundImage: fotoUrl != null
          ? NetworkImage(fotoUrl) as ImageProvider
          : null,
      child: fotoUrl == null
          ? Icon(Icons.person, color: Colors.white, size: 30)
          : null,
    );
  },
),
    SizedBox(width: 15),
    FutureBuilder<String>(
      future: _obterNomeUsuario(),
      builder: (context, snapshot) {
        String nomeUsuario = snapshot.data ?? "Irmão";
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Bem-vindo,", style: TextStyle(color: Colors.grey, fontSize: 14)),
            Text(
              "Irmão $nomeUsuario",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: const Color(0xFF4A6DA7),
              ),
            ),
          ],
        );
      },
    ),
  ],
),
                      
                    
                      const SizedBox(height: 25),
                     

// ✅ DESIGNAÇÕES DINÂMICAS (COLE ESTE CÓDIGO)
FutureBuilder<Map<String, dynamic>>(
  future: _carregarDesignacoesUsuario(semanaAtiva),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (snapshot.hasError) {
      print("❌ Erro no FutureBuilder: ${snapshot.error}");
      return _buildMensagemErro('Erro ao carregar designações');
    }
    
    if (!snapshot.hasData) {
      print("⚠️ FutureBuilder não tem dados");
      return _buildMensagemSemDesignacoes();
    }
    
    final resultado = snapshot.data!;
    
    // ✅ CORREÇÃO CRÍTICA - CAST CORRETO:
    final designacoesRaw = resultado['designacoes'] as List<dynamic>;
    
    // Debug: verifica o tipo
    print("🔍 FutureBuilder - Tipo de designacoesRaw: ${designacoesRaw.runtimeType}");
    print("🔍 FutureBuilder - Quantidade: ${designacoesRaw.length}");
    
    // Converte corretamente
    final designacoes = designacoesRaw.whereType<QueryDocumentSnapshot>().toList();
    
    print("🔍 FutureBuilder - Designações convertidas: ${designacoes.length}");
    
    if (designacoes.isEmpty) {
      print("⚠️ FutureBuilder: lista vazia após conversão");
      return _buildMensagemSemDesignacoes();
    }
    
    // ✅ AGORA EXIBE CORRETAMENTE
    return Column(
      children: [
        Text(
          "SUAS PRÓXIMAS PARTES:",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 10),
        ...designacoes.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final tipoParte = data['tipo_parte'] ?? 'Parte';
          final semana = data['semana'] ?? semanaAtiva;
          
          String nomeExibicao = tipoParte;
          if (tipoParte == 'Presidente') {
            nomeExibicao = 'Presidente da Reunião';
          } else if (tipoParte == 'meio_ora_ini' || tipoParte == 'Oracao Inicial') {
            nomeExibicao = 'Oração Inicial';
          } else if (tipoParte == 'meio_ora_fim') {
            nomeExibicao = 'Oração Final';
          }
          
          return Card(
            color: _getCorPorSemana(semana), // ← Use a função de cores
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: Text(
                nomeExibicao,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                "Semana de $semana",
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 20,
              ),
            ),
          );
        }).toList(),
      ],
    );
  },
),


const SizedBox(height: 25),


Card(
  elevation: 3,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  color: Colors.red[50]?.withOpacity(0.9),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      "⚠️ Caso o irmão não consiga realizar suas designações, por favor, procure os irmãos Augusto, Paulo ou Wesley.",
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFFB71C1C),
        fontWeight: FontWeight.w500,
      ),
      textAlign: TextAlign.center, // Ou TextAlign.left se preferir
    ),
  ),
),
const SizedBox(height: 30), 

             
                      Text("PROGRAMAÇÃO DO MEIO DE SEMANA ($semanaAtiva)", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14, color: Colors.grey[700])) , 
                      
   
   const SizedBox(height: 10),
   
   Card(
  elevation: 2,
  child: Column(
    children: [
      _itemRow("Presidente", d?['meio_pres'] ?? ""),
      _itemRow("Oração Inicial", d?['meio_ora_ini'] ?? ""),
      _itemRow("Tesouros da Palavra", d?['meio_tesouros_palavra'] ?? ""),
      _itemRow("Joias Espirituais", d?['meio_joias_espirituais'] ?? ""),
      _itemRow("Leitura da Bíblia", d?['meio_leitura_biblia'] ?? ""),
      _itemRow("Iniciando Conversas", d?['meio_iniciando_conversas'] ?? ""),
      _itemRow("Cultivando Interesse", d?['meio_cultivando_interesse'] ?? ""),
      _itemRow("Fazendo Discípulos", d?['meio_fazendo_discipulos'] ?? ""),
      _itemRow("Cântico", d?['meio_cantico_meio'] ?? ""),
      _itemRow("Discurso", d?['meio_discurso'] ?? ""),
      _itemRow("Necessidades Locais", d?['meio_necessidades_locais'] ?? ""),
      _itemRow("Estudo Bíblico", d?['meio_estudo_biblico'] ?? ""),
      _itemRow("Dirigente", d?['meio_dirigente_estudo'] ?? ""),
      _itemRow("Leitor", d?['meio_leitor_estudo'] ?? ""),
      _itemRow("Comentários Finais", d?['meio_comentarios_finais'] ?? ""),
      _itemRow("Cântico Fim", d?['meio_cantico_fim'] ?? ""),
      _itemRow("Oração Final", d?['meio_ora_fim'] ?? ""),
    ],
  ),
),
                      
                      
                      const SizedBox(height: 30),
                      
                      Text("PROGRAMAÇÃO DO FIM DE SEMANA ($semanaAtiva)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14,color: Colors.grey[700])),
                      
                      const SizedBox(height: 10),
                      
                      
                      Card(
  elevation: 2,
  child: Column(
    children: [
      _itemRow("Presidente", d?['fim_pres'] ?? ""),
      _itemRow("Cântico N°", d?['fim_can'] ?? ""),
      _itemRow("Discurso", d?['fim_dis'] ?? ""),
      _itemRow("Orador", d?['fim_ora'] ?? ""),
      _itemRow("Sentinela", d?['fim_sen'] ?? ""),
      _itemRow("Dirigente", d?['fim_dir'] ?? ""),
      _itemRow("Leitor", d?['fim_lei'] ?? ""),
    ],
  ),
),
                      const SizedBox(height: 15),
                     
                      Text("LIMPEZA DO SALÃO", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
                      Card(
                        color: Colors.green[50],
                        elevation: 2,
                        child: ListTile(
                          leading: Icon(Icons.cleaning_services, color: Colors.green[700]),
                          title: Text("O grupo da limpeza desta semana é do irmão ${d?['responsavelLimpeza'] ?? '---'}", style: TextStyle(color: Colors.green[900])),
                        ),
                      ),
                      const SizedBox(height: 40),
                      ElevatedButton(
                        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const TelaLogin())),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], minimumSize: const Size(double.infinity, 50)),
                        child: const Text("SAIR DO APLICATIVO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _cardParte(String t, String d) {
    return Card(
      color: Colors.blue[50],
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: const Icon(Icons.star, color: Colors.amber),
        title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(d, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

Widget _itemRow(String label, String value) {
  // Se o valor for vazio, não mostra a linha
  if (value.isEmpty || value == "---" || value.trim().isEmpty) {
    return const SizedBox.shrink();
  }
  
  // MAPA DE EMOJIS CORRETO - COMBINA COM SEUS LABELS
  final emojiMap = {
    // MEIO DE SEMANA (EXATAMENTE como está no seu código)
    'Presidente': '👨‍💼 ',
    'Oração Inicial': '🙏 ',
    'Tesouros da Palavra': '📖 ',
    'Joias Espirituais': '💎 ',
    'Leitura da Bíblia': '📖 ',
    'Iniciando Conversas': '💬 ',
    'Cultivando Interesse': '💬 ',
    'Fazendo Discípulos': '💬 ',
    'Cântico': '🎶 ',
    'Discurso': '🗣 ',
    'Necessidades Locais': '🗣 ',
    'Estudo Bíblico': '📚 ',
    'Dirigente': '👨',          
    'Leitor': '👨',             
    'Comentários Finais': '🗣', // Sem emoji
    'Cântico Fim': '🎶',        // Sem emoji
    'Oração Final': '🙏 ',
    
    // FIM DE SEMANA (EXATAMENTE como está no seu código)
    'Presidente': '👨‍💼 ',     // Mesmo emoji que Meio de Semana
    'Cântico N°': '🎶',        
    'Discurso': '🗣 ',
    'Orador': '🗣 ',
    'Sentinela': '📚 ',
    'Dirigente': '👨',         
    'Leitor': '👨',            
  };
  
  // Pega o emoji correspondente (ou string vazia se não existir)
  final emoji = emojiMap[label] ?? '';
  
  return Container(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: Colors.black.withOpacity(0.15),
          width: 0.8,
        ),
      ),
    ),
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // LABEL COM EMOJI (SE HOUVER)
        Text(
          '$emoji$label', // Concatena emoji + label
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[800],
            fontWeight: FontWeight.w500,
          ),
        ),
        // VALOR (NOME DO IRMÃO)
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Color.fromARGB(255, 0, 1, 8),
          ),
        ),
      ],
    ),
  );
}

// 1. Método para carregar designações
Future<Map<String, dynamic>> _carregarDesignacoesUsuario(String semanaAtiva) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final idIrmaoLogado = prefs.getString('usuario_id_irmao') ?? '';
    
    // ✅ ADICIONE ESTES PRINTS DE DEBUG
    print("=== 🔍 [PAINEL USUÁRIO] DEBUG ===");
    print("1. ID salvo no SharedPreferences: '$idIrmaoLogado'");
    
    if (idIrmaoLogado.isEmpty) {
      print("❌ ERRO: ID ESTÁ VAZIO!");
      return {'designacoes': []};
    }
    
    // ✅ BUSCA SIMPLES - SEM FILTRO DE SEMANA
    print("2. Buscando designações no Firestore...");
    final snapshot = await FirebaseFirestore.instance
        .collection('designacoes')
        .where('id_irmao', isEqualTo: idIrmaoLogado)
        .get();
    
    print("3. Total encontrado: ${snapshot.docs.length}");
    
    if (snapshot.docs.isNotEmpty) {
      print("4. Designações encontradas:");
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        print("   • ${data['tipo_parte']} | ${data['semana']}");
      }
    }
    
    print("=== 🔍 DEBUG FINALIZADO ===");
    
    return {'designacoes': snapshot.docs};
  } catch (e) {
    print('❌ ERRO: $e');
    return {'designacoes': []};
  }
}

  // 2. Mensagem de erro
  Widget _buildMensagemErro(String msg) {
    return Column(
      children: [
        Text(
          "SUAS PRÓXIMAS PARTES",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 10),
        Card(
          color: Colors.red[50],
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(msg, style: const TextStyle(color: Colors.red)),
          ),
        ),
      ],
    );
  }

  // 3. Mensagem sem designações
  Widget _buildMensagemSemDesignacoes() {
    return Column(
      children: [
        Text(
          "SUAS PRÓXIMAS PARTES",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.all(8.0),
          child: Text(
            "Você não possui designações para esta semana",
            style: TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }


 Color _getCorPorSemana(String semana) {
        if (semana.contains('05-11')) {
          return const Color(0xFFE3F2FD); // Azul claro
        }
        if (semana.contains('12-18')) {
          return const Color(0xFFE8F5E8); // Verde claro
        }
        if (semana.contains('19-25')) {
          return const Color(0xFFFFF8E1); // Amarelo claro
        }
        if (semana.contains('26')) {
          return const Color(0xFFFFF3E0); // Laranja claro
        }
        return const Color(0xFFF5F5F5); // Cinza padrão
      }

Future<String> _obterNomeUsuario() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final nome = prefs.getString('usuario_nome') ?? 'Irmão';
    return nome;
  } catch (e) {
    print("Erro ao obter nome do usuário: $e");
    return "Irmão";
  }
}
Future<String?> _obterFotoUrl() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final idIrmao = prefs.getString('usuario_id_irmao') ?? '';
    
    if (idIrmao.isEmpty) return null;
    
    final snapshot = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(idIrmao)
        .get();
    
    final fotoUrl = snapshot.data()?['foto_url'] as String?;
    return (fotoUrl != null && fotoUrl.isNotEmpty) ? fotoUrl : null;
  } catch (e) {
    return null;
  }
}

}


class TelaCadastroUsuarios extends StatefulWidget {
  const TelaCadastroUsuarios({super.key});
  @override
  _TelaCadastroUsuariosState createState() => _TelaCadastroUsuariosState();
}

class _TelaCadastroUsuariosState extends State<TelaCadastroUsuarios> {
  final _nomeController = TextEditingController();
  final _idController = TextEditingController();
  final _senhaController = TextEditingController();
  int _grupoLimpeza = 1;

  File? _fotoSelecionada;
  String? _urlFoto;
  bool _enviandoFoto = false;

  Future<void> _cadastrarUsuario() async {
  if (_nomeController.text.isEmpty || _idController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Preencha todos os campos!")),
    );
    return;
  }

  final dadosUsuario = {
    'nome': _nomeController.text,
    'id_irmao': _idController.text,
    'senha': _senhaController.text.isEmpty ? "irmao123" : _senhaController.text,
    'grupo_limpeza': _grupoLimpeza,
    'fcm_token': '',
    'data_cadastro': FieldValue.serverTimestamp(),
    'foto_url': _urlFoto ?? '', // ← LINHA MAIS IMPORTANTE
  };

  await FirebaseFirestore.instance.collection('usuarios').doc(_idController.text).set(dadosUsuario);

  _nomeController.clear();
  _idController.clear();
  _senhaController.clear();
  setState(() {
    _fotoSelecionada = null;
    _urlFoto = null;
  });
  
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Irmão cadastrado!")),
  );
}
Future<void> _escolherFoto() async {
  try {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      // PARA WEB: File diferente
      final file = File(pickedFile.path);
      print("📸 Foto selecionada: ${file.path}");
      
      setState(() {
        _fotoSelecionada = file;
      });
      
      await _uploadFoto();
    }
  } catch (e) {
    print("❌ Erro ao escolher foto: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Erro: ${e.toString()}")),
    );
  }
}

  // MÉTODO PARA FAZER UPLOAD
 Future<void> _uploadFoto() async {
  print("=== 🚀 UPLOAD WEB ===");
  
  if (_fotoSelecionada == null) {
    print("❌ Nenhuma foto selecionada");
    return;
  }
  
  print("👤 ID: '${_idController.text}'");
  
  setState(() => _enviandoFoto = true);
  
  try {
    // PARA WEB: Converter File para bytes
    final bytes = await _fotoSelecionada!.readAsBytes();
    final metadata = SettableMetadata(contentType: 'image/jpeg');
    
    final nomeArquivo = 'usuarios/${_idController.text}.jpg';
    final ref = FirebaseStorage.instance.ref().child(nomeArquivo);
    
    print("⏳ Enviando ${bytes.length} bytes...");
    
    // Upload para Web
    await ref.putData(bytes, metadata);
    
    _urlFoto = await ref.getDownloadURL();
    print("✅ URL: $_urlFoto");
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Foto salva!")),
    );
    
  } catch (e) {
    print("❌ ERRO: ${e.toString()}");
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("❌ Erro: ${e.toString()}")),
    );
  } finally {
    setState(() => _enviandoFoto = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CADASTRAR IRMÃOS", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
            onTap: _escolherFoto,
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey[300],
              backgroundImage: _fotoSelecionada != null
    ? FileImage(_fotoSelecionada!)
    : (_urlFoto != null ? NetworkImage(_urlFoto!) : null) as ImageProvider?,
              child: _fotoSelecionada == null && _urlFoto == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                       
                       
                        Icon(Icons.camera_alt, size: 30, color: Colors.grey[600]),
                       
                       
                        SizedBox(height: 5),
                        Text("Clique para\nadicionar foto", 
                             textAlign: TextAlign.center,
                             style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                      ],
                    )
                  : null,
            ),
          ),
          if (_enviandoFoto) ...[
            SizedBox(height: 10),
            LinearProgressIndicator(),
          ],
          SizedBox(height: 20),
          // ============ FIM DO BLOCO DE FOTO ============
          
          TextField(
            controller: _nomeController,
            decoration: const InputDecoration(labelText: "Nome Completo do Irmão"),
          ),
            const SizedBox(height: 10),
            TextField(
              controller: _idController,
              decoration: const InputDecoration(labelText: "ID de Acesso (ex: joaquim123)"),
            ),
           


           const SizedBox(height: 10),
TextField(
  controller: _senhaController,
  obscureText: true,
  decoration: const InputDecoration(labelText: "Senha: mínimo 6 digitos"),
),
const SizedBox(height: 10),
Row(
  children: [
    const Text("Grupo de Limpeza: "),
                DropdownButton<int>(
                  value: _grupoLimpeza,
                  items: [1, 2, 3, 4].map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text("Grupo $value"),
                    );
                  }).toList(),
                  onChanged: (novoValor) {
                    setState(() => _grupoLimpeza = novoValor!);
                  },
                ),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _cadastrarUsuario,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("SALVAR NO BANCO DE DADOS"),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const Text("IRMÃOS CADASTRADOS", style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  
                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
  var doc = snapshot.data!.docs[index];
  Map<String, dynamic> dados = doc.data() as Map<String, dynamic>;

  // Blindagem contra campos ausentes
  String nomeExibir = dados.containsKey('nome') ? dados['nome'] : "Usuário sem nome";
  String idExibir = dados.containsKey('id_irmao') ? dados['id_irmao'] : "Sem ID";
  int grupoExibir = dados.containsKey('grupo_limpeza') ? dados['grupo_limpeza'] : 0;

  return ListTile(
    leading: const Icon(Icons.person),
    title: Text(nomeExibir, style: const TextStyle(fontWeight: FontWeight.bold)),
    // Aqui estava o erro de digitação anterior:
    subtitle: Text("ID: $idExibir | Grupo: $grupoExibir"), 
    trailing: IconButton(
      icon: const Icon(Icons.delete, color: Colors.red),
      onPressed: () => doc.reference.delete(),
    ),
  );
},
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// ============ NOVA TELA PARA CONFIGURAR SEMANAS ============

class TelaConfigurarSemanas extends StatefulWidget {
  const TelaConfigurarSemanas({super.key});
  @override
 _TelaConfigurarSemanasState  createState() => _TelaConfigurarSemanasState();
}

class _TelaConfigurarSemanasState extends State<TelaConfigurarSemanas> {
  final TextEditingController _ctrlMes = TextEditingController();
  final List<TextEditingController> _controllersSemanas = List.generate(4, (_) => TextEditingController());
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarConfigAtual();
  }



  Future<void> _carregarConfigAtual() async {
    setState(() => _carregando = true);
    
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('config_meses')
          .doc('mes_atual')
          .get();
      
      if (snapshot.exists) {
        final dados = snapshot.data() as Map<String, dynamic>;
        _ctrlMes.text = dados['mes'] ?? '';
        final semanas = List<String>.from(dados['semanas'] ?? []);
        
        for (int i = 0; i < _controllersSemanas.length && i < semanas.length; i++) {
          _controllersSemanas[i].text = semanas[i];
        }
      } else {
        // Valores padrão
        _ctrlMes.text = "Fevereiro 2026";
        _controllersSemanas[0].text = "02-08 Fev";
        _controllersSemanas[1].text = "09-15 Fev";
        _controllersSemanas[2].text = "16-22 Fev";
        _controllersSemanas[3].text = "23-29 Fev";
      }
    } catch (e) {
      print("Erro ao carregar configuração: $e");
    } finally {
      setState(() => _carregando = false);
    }
  }

 
     Future<void> _salvarConfiguracao() async {
    print("🔄 SALVANDO CONFIGURAÇÃO...");
    
    // Coleta os dados
    final String mes = _ctrlMes.text.trim();
    final List<String> semanas = [];
    
    for (var controller in _controllersSemanas) {
      semanas.add(controller.text.trim());
    }
    
    print("📝 Mês: $mes");
    print("📝 Semanas: $semanas");
    
    // Validação
    if (mes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Digite o nome do mês!")),
      );
      return;
    }
    
    for (int i = 0; i < semanas.length; i++) {
      if (semanas[i].isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Digite a semana ${i + 1}!")),
        );
        return;
      }
    }
    
    try {
      print("📡 Salvando no Firebase...");
      await FirebaseFirestore.instance
          .collection('config_meses')
          .doc('mes_atual')
          .set({
            'mes': mes,
            'semanas': semanas,
            'atualizado_em': FieldValue.serverTimestamp(),
          });
      
      print("✅ Salvo no Firebase!");
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Configuração salva com sucesso!"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
      
      await Future.delayed(const Duration(seconds: 2));
      
      print("🔙 Voltando para PainelAdmin...");
      if (mounted) {
        Navigator.pop(context);
      }
      
    } catch (e) {
      print("❌ ERRO: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Erro ao salvar: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("CONFIGURAR SEMANAS"),
          backgroundColor: Colors.purple[800],
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("CONFIGURAR SEMANAS DO MÊS"),
        backgroundColor: Colors.purple[800],
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "MÊS ATUAL",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        backgroundColor: Color(0xFF6A1B9A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _ctrlMes,
                      decoration: const InputDecoration(
                        labelText: "Ex: Fevereiro 2026",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_month),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 25),
            const Text(
              "SEMANAS DO MÊS",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                backgroundColor: Color(0xFF6A1B9A),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Configure as 4 semanas que aparecerão nas abas:",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            
            for (int i = 0; i < _controllersSemanas.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Semana ${i + 1}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _controllersSemanas[i],
                        decoration: InputDecoration(
                          hintText: _getExemploSemana(i),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.save, size: 24),
              label: const Text(
                "SALVAR CONFIGURAÇÃO DO MÊS",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              onPressed: _salvarConfiguracao,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple[800],
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            
            const SizedBox(height: 15),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                side: BorderSide(color: Colors.grey[400]!),
              ),
              child: const Text(
                "CANCELAR",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  String _getExemploSemana(int index) {
    final exemplos = ["02-08 Fev", "09-15 Fev", "16-22 Fev", "23-29 Fev"];
    return index < exemplos.length ? exemplos[index] : "Ex: 01-07 Mar";
  }
}