import { useEffect, useState } from 'react';
import {
  FlatList,
  Pressable,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { StatusBar } from 'expo-status-bar';

// "type" é o TypeScript descrevendo o formato dos nossos dados.
// Se você errar o nome de um campo, o editor te avisa na hora.
type Nota = {
  id: string;
  texto: string;
  feita: boolean;
};

// Chave usada pra guardar as notas no armazenamento do celular.
const CHAVE_STORAGE = '@notas-app:notas';

export default function App() {
  // ESTADO: são os dados que, quando mudam, fazem a tela se atualizar sozinha.
  // useState devolve [valorAtual, funcaoQueMudaOValor].
  const [texto, setTexto] = useState('');
  const [notas, setNotas] = useState<Nota[]>([]);

  // useEffect roda um "efeito" depois que a tela aparece.
  // O [] no final diz: "rode só uma vez, quando o app abrir".
  useEffect(() => {
    carregarNotas();
  }, []);

  // Lê as notas salvas no celular e coloca no estado.
  async function carregarNotas() {
    const salvo = await AsyncStorage.getItem(CHAVE_STORAGE);
    if (salvo) {
      setNotas(JSON.parse(salvo));
    }
  }

  // Atualiza o estado E grava no celular (pra não perder ao fechar o app).
  async function salvarNotas(novas: Nota[]) {
    setNotas(novas);
    await AsyncStorage.setItem(CHAVE_STORAGE, JSON.stringify(novas));
  }

  // Cria uma nota nova a partir do que foi digitado.
  function adicionarNota() {
    const limpo = texto.trim();
    if (!limpo) return; // ignora se estiver vazio
    const nova: Nota = {
      id: String(Date.now()), // timestamp como id único
      texto: limpo,
      feita: false,
    };
    salvarNotas([nova, ...notas]); // a nova entra no começo
    setTexto(''); // limpa o campo de digitação
  }

  // Marca/desmarca uma nota como feita.
  function alternarFeita(id: string) {
    const atualizadas = notas.map((n) =>
      n.id === id ? { ...n, feita: !n.feita } : n
    );
    salvarNotas(atualizadas);
  }

  // Remove uma nota pelo id.
  function removerNota(id: string) {
    salvarNotas(notas.filter((n) => n.id !== id));
  }

  return (
    <View style={styles.container}>
      <StatusBar style="light" />
      <Text style={styles.titulo}>Minhas Notas</Text>

      {/* Campo de digitação + botão de adicionar */}
      <View style={styles.linha}>
        <TextInput
          style={styles.input}
          placeholder="Digite uma nota..."
          placeholderTextColor="#8a8a9e"
          value={texto}
          onChangeText={setTexto}
          onSubmitEditing={adicionarNota}
          returnKeyType="done"
        />
        <Pressable
          style={({ pressed }) => [
            styles.botao,
            pressed && styles.botaoPressionado,
          ]}
          onPress={adicionarNota}
        >
          <Text style={styles.botaoTexto}>+</Text>
        </Pressable>
      </View>

      {/* Lista: o FlatList é otimizado pra mostrar muitos itens */}
      <FlatList
        data={notas}
        keyExtractor={(item) => item.id}
        contentContainerStyle={styles.lista}
        ListEmptyComponent={
          <Text style={styles.vazio}>
            Nenhuma nota ainda. Adicione a primeira!
          </Text>
        }
        renderItem={({ item }) => (
          <ItemNota
            nota={item}
            aoAlternar={() => alternarFeita(item.id)}
            aoRemover={() => removerNota(item.id)}
          />
        )}
      />
    </View>
  );
}

// COMPONENTE separado: recebe dados por "props" e só sabe exibir.
// Separar em componentes deixa o código mais fácil de ler e reusar.
type ItemNotaProps = {
  nota: Nota;
  aoAlternar: () => void;
  aoRemover: () => void;
};

function ItemNota({ nota, aoAlternar, aoRemover }: ItemNotaProps) {
  return (
    <View style={styles.item}>
      <Pressable style={styles.areaTexto} onPress={aoAlternar}>
        <Text style={[styles.itemTexto, nota.feita && styles.itemTextoFeito]}>
          {nota.feita ? '✓  ' : '○  '}
          {nota.texto}
        </Text>
      </Pressable>
      <Pressable onPress={aoRemover} hitSlop={10}>
        <Text style={styles.remover}>✕</Text>
      </Pressable>
    </View>
  );
}

// ESTILOS: no React Native é tudo objeto JS (parecido com CSS, mas não igual).
const styles = StyleSheet.create({
  container: {
    flex: 1, // ocupa a tela inteira
    backgroundColor: '#12121a',
    paddingTop: 64,
    paddingHorizontal: 20,
  },
  titulo: {
    color: '#ffffff',
    fontSize: 30,
    fontWeight: '700',
    marginBottom: 20,
  },
  linha: {
    flexDirection: 'row',
    gap: 10,
    marginBottom: 20,
  },
  input: {
    flex: 1,
    backgroundColor: '#1e1e2a',
    borderRadius: 12,
    paddingHorizontal: 16,
    paddingVertical: 14,
    color: '#ffffff',
    fontSize: 16,
  },
  botao: {
    backgroundColor: '#4f7cff',
    borderRadius: 12,
    width: 54,
    alignItems: 'center',
    justifyContent: 'center',
  },
  botaoPressionado: {
    opacity: 0.7,
  },
  botaoTexto: {
    color: '#ffffff',
    fontSize: 28,
    fontWeight: '600',
    lineHeight: 30,
  },
  lista: {
    gap: 10,
    paddingBottom: 40,
  },
  vazio: {
    color: '#6b6b80',
    textAlign: 'center',
    marginTop: 40,
    fontSize: 15,
  },
  item: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: '#1e1e2a',
    borderRadius: 12,
    paddingVertical: 14,
    paddingHorizontal: 16,
  },
  areaTexto: {
    flex: 1,
  },
  itemTexto: {
    color: '#ffffff',
    fontSize: 16,
  },
  itemTextoFeito: {
    color: '#6b6b80',
    textDecorationLine: 'line-through',
  },
  remover: {
    color: '#ff5c7a',
    fontSize: 16,
    fontWeight: '700',
    paddingLeft: 12,
  },
});
