async function fetchTeamsPokemon(teamA, teamB) {
  const { data, error } = await supabase
    .from('team_pokemon')
    .select(`
      team_id,
      slot_index,
      pokemon (
        id,
        name,
        power,
        life,
        pokemon_type ( name )
      )
    `)
    .in('team_id', [teamA, teamB])
    .order('team_id')
    .order('slot_index')

  if (error) throw error
  return data
}

async function fetchWeaknessMatrix() {
  const { data, error } = await supabase
    .from('weakness')
    .select(`
      factor,
      attacker:type1 ( name ),
      defender:type2 ( name )
    `)

  if (error) throw error

  const matrix = {}
  data.forEach(row => {
    const a = row.attacker.name
    const d = row.defender.name
    matrix[a] ??= {}
    matrix[a][d] = row.factor
  })

  return matrix
}

async function simulateBattle(teamA, teamB) {
  const pokemonData = await fetchTeamsPokemon(teamA, teamB)
  const weakness = await fetchWeaknessMatrix()

  const teamAPokemon = pokemonData.filter(p => p.team_id === teamA)
  const teamBPokemon = pokemonData.filter(p => p.team_id === teamB)

  if (!teamAPokemon.length || !teamBPokemon.length) {
    throw new Error('One or both teams have no Pokémon')
  }

  let i = 0
  let j = 0
  let round = 1

  let pA = { ...teamAPokemon[i].pokemon }
  let pB = { ...teamBPokemon[j].pokemon }

  const battleLog = []

  while (pA && pB && round <= 100) {
    const typeA = pA.pokemon_type.name
    const typeB = pB.pokemon_type.name

    const factorA = weakness[typeA]?.[typeB] ?? 1
    const factorB = weakness[typeB]?.[typeA] ?? 1

    pA.life -= pB.power * factorB
    pB.life -= pA.power * factorA

    battleLog.push({
      round,
      teamA: { name: pA.name, life: Math.max(pA.life, 0) },
      teamB: { name: pB.name, life: Math.max(pB.life, 0) }
    })

    if (pA.life <= 0) {
      i++
      pA = teamAPokemon[i] ? { ...teamAPokemon[i].pokemon } : null
    }

    if (pB.life <= 0) {
      j++
      pB = teamBPokemon[j] ? { ...teamBPokemon[j].pokemon } : null
    }

    round++
  }

 let winner
if (pA && !pB) {
  winner = 'Team A wins 🏆'
} else if (!pA && pB) {
  winner = 'Team B wins 🏆'
} else {
  winner = 'Draw 🤝 (Both teams exhausted)'
}


  return { winner, battleLog }
}
window.simulateBattle = simulateBattle
