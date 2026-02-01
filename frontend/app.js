const supabaseUrl = 'https://acsaueiorvvzorwhqajj.supabase.co'
const supabaseKey = 'sb_publishable_KNWHLKcMoT46QueC1FzCeA_3vU2aZET'

const client = supabase.createClient(supabaseUrl, supabaseKey)
window.supabase = client

/* -----------------------------
   Load Pokémon list
----------------------------- */
async function loadPokemon() {
  const { data, error } = await client
    .from('pokemon')
    .select('id, name')
    .order('name')

  if (error) {
    alert(error.message)
    return
  }

  const container = document.getElementById('pokemonList')
  container.innerHTML = ''

  data.forEach(p => {
    const checkbox = document.createElement('input')
    checkbox.type = 'checkbox'
    checkbox.value = p.id

    container.appendChild(checkbox)
    container.appendChild(document.createTextNode(' ' + p.name))
    container.appendChild(document.createElement('br'))
  })
}

loadPokemon()

/* -----------------------------
   Create Team
----------------------------- */
async function createTeam() {
  const teamName = document.getElementById('teamName').value.trim()

  if (!teamName) {
    alert('Enter a team name')
    return
  }

  const selected = [...document.querySelectorAll('input[type=checkbox]:checked')]
    .map(cb => cb.value)

  if (selected.length !== 6) {
    alert('Select exactly 6 Pokémon')
    return
  }

  const { error } = await client.rpc('create_team', {
    p_team_name: teamName,
    p_pokemon_ids: selected
  })

  if (error) {
    alert(error.message)
  } else {
    alert('Team created successfully!')
    loadTeams()
  }
}

/* -----------------------------
   Load Teams by Power
----------------------------- */
async function loadTeams() {
  const { data, error } = await client.rpc('get_teams_ordered_by_power')

  if (error) {
    alert(error.message)
    return
  }

  document.getElementById('teamsOutput').textContent =
    JSON.stringify(data, null, 2)
}

loadTeams()


async function startBattle() {
  const teamA = prompt('Enter Team A ID')
  const teamB = prompt('Enter Team B ID')

  console.log('Team A:', teamA)
  console.log('Team B:', teamB)

  try {
    const result = await simulateBattle(teamA, teamB)
    console.log(result)

    document.getElementById('battleOutput').textContent =
      JSON.stringify(result, null, 2)
  } catch (err) {
    alert(err.message)
    console.error(err)
  }
}
