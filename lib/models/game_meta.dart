class GameMeta {
  final String id; // fx "never" eller "categories"
  final String name;
  final String description;
  final int minPlayers;
  final int maxPlayers;

  const GameMeta({
    required this.id,
    required this.name,
    required this.description,
    required this.minPlayers,
    required this.maxPlayers,
  });
}
