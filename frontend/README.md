Pokémon Team Battle Simulator
Project Overview

This project is a Pokémon Team Builder and Battle Simulator built using Supabase (PostgreSQL) and Vanilla JavaScript.

Users can:

Create Pokémon teams (exactly 6 Pokémon)

View teams ranked by total power

Simulate battles between two teams using Pokémon type weaknesses

View round-by-round battle logs and final results

_________________________________________________________________

Tech Stack

Backend

PostgreSQL (Supabase)

PL/pgSQL Functions

SQL Views

Frontend

HTML

JavaScript

Supabase JS SDK (v2)

________________________________________________________________
Database Schema
Tables

pokemon_type

pokemon

weakness

team

team_pokemon

View

team_with_power – calculates total team power

Functions

create_team(team_name, pokemon_ids[])

get_teams_ordered_by_power()

________________________________________________________________
📐 Core Rules & Constraints

Each team must contain exactly 6 Pokémon

Pokémon power range: 10–100

Pokémon life range: 50–100

Type effectiveness controlled by weakness matrix

Teams are ranked automatically by total power

________________________________________________________________

🧠 Battle Logic Explanation

Two team IDs are provided

Pokémon battle slot-by-slot

Each round:

Life reduced using:

damage = opponent_power × weakness_factor

__________________________________________________________________
Weakness factor:

Fire > Grass = 2.0

Fire < Water = 0.5

Same type = 1.0

When a Pokémon faints → next Pokémon enters

Battle ends when:

One team still has Pokémon → Winner

Both teams exhausted → Draw

________________________________________________________________
🖥 Frontend Features
Create Team

Enter team name

Select exactly 6 Pokémon

Click Create Team

View Teams

Teams ranked by total power (JSON output)

Start Battle

Click Start Battle

Enter Team A ID

Enter Team B ID

View:

Winner

Round-by-round battle log

______________________________________________________________

How to Test the Project

1. Open index.html in browser

2. Create teams using UI (select 6 checkboxes)

3. Copy team IDs from ranked list eg. (team A ID is 'bd9b1c0b-14a4-401b-be6b-3cf6e4d2800c' and team B ID is '8fbbe7c0-fd29-4da4-926d-f7834f5612b0')

4. Click Start Battle

5. Paste Team A & Team B IDs eg. (paste just the id like team A ID-paste(bd9b1c0b-14a4-401b-be6b-3cf6e4d2800c), for team B ID paste (8fbbe7c0-fd29-4da4-926d-f7834f5612b0) then the battle output appears on UI)

6. Observe battle output