import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokédex',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const PokemonListPage(),
    );
  }
}

class PokemonListPage extends StatefulWidget {
  const PokemonListPage({super.key});

  @override
  State<PokemonListPage> createState() => _PokemonListPageState();
}

class _PokemonListPageState extends State<PokemonListPage> {
  List pokemons = [];
  List filteredPokemons = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPokemons();
  }

  Future<void> fetchPokemons() async {
    final url = Uri.parse("https://pokeapi.co/api/v2/pokemon?limit=151");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        pokemons = data['results'];
        filteredPokemons = pokemons;
        isLoading = false;
      });
    }
  }

  void filterPokemons(String query) {
    final results = pokemons.where((p) {
      final name = p['name'].toString().toLowerCase();
      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredPokemons = results;
    });
  }

  String capitalize(String s) => s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pokédex")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    onChanged: filterPokemons,
                    decoration: const InputDecoration(
                      labelText: "Pesquisar Pokémon",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredPokemons.isEmpty
                      ? const Center(child: Text("Nenhum Pokémon encontrado"))
                      : ListView.builder(
                          itemCount: filteredPokemons.length,
                          itemBuilder: (context, index) {
                            final pokemon = filteredPokemons[index];
                            final id = pokemons.indexOf(pokemon) + 1;
                            final imageUrl =
                                "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png";

                            return ListTile(
                              leading: Image.network(imageUrl),
                              title: Text(capitalize(pokemon['name'])),
                              subtitle: Text("Nº $id"),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}