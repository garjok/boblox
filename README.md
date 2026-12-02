# Ready Chess Go

Roblox MVP project for a minimal social chess game.

## Requirements

- Roblox Studio
- Rojo 7+
- Rojo Roblox Studio plugin

## Setup

1. Install Rojo 7 and its Studio plugin.
2. Open Roblox Studio and create an empty place.
3. Run `rojo serve` in this project folder.
4. Connect with the Studio plugin.
5. Press Play.

## MVP Features

- Open park-style chess plaza with lawns, stone paths, a fountain, flower beds, trees, benches, lamps, wind-blown motes, and daylight effects
- Walk up and press E to join a 1v1 table or watch its active match
- Players wait seated and opponents sit in the opposite chair
- Play against Easy, Medium, or Hard bot opponents
- Server-authoritative standard chess validation
- 10-minute chess clock
- Automatic matchmaking
- Distinct 3D chess-piece silhouettes displayed on active lobby tables
- High-contrast black-and-white chessboard with improved horse-shaped knight pieces
- Shared board, piece, and move-effect cosmetic registries for future skins
- Legal-move and capture hints with immediate move feedback and server rollback
- Clickable pawn promotion choices: Queen, Rook, Bishop, or Knight
- Server-validated check and checkmate detection, including bot games
- Castling and en passant are included in legal-move and checkmate validation
- Draws by agreement, stalemate, insufficient material, the fifty-move rule, and threefold repetition
- Match result popup with checkmate reason, rating change, and current/best win streak
- Responsive lobby and chessboard UI for touchscreens and narrow mobile displays
- Resign
- Rating and leaderboard
- Minimal lobby HUD
- Profile persistence
- Daily coin rewards

## Testing in Studio

- Use **Test > Start** with 2 players to try table-based 1v1 and spectating.
- Use **Play** to test the bot difficulty selector with one player.
- The server generates the lobby and tables when the place starts; no manual map
  setup is needed.
