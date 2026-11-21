# Créditos de assets

O código, a história, o cenário e as criaturas de **FALSE** são conteúdo original
do projeto. Os assets externos abaixo permanecem sob as licenças de seus autores.

## Poly Haven — licença CC0 1.0

Os seguintes arquivos foram baixados em resolução 1K:

- `assets/dikhololo_night_1k.hdr` — **Dikhololo Night**, HDRI de céu estrelado
  criado por Greg Zaal. [Página do asset](https://polyhaven.com/a/dikhololo_night).
- `assets/brown_planks_04_diff_1k.jpg`,
  `assets/brown_planks_04_nor_gl_1k.jpg` e
  `assets/brown_planks_04_rough_1k.jpg` — mapas PBR de **Brown Planks 04**,
  por Rob Tuytel. [Página do asset](https://polyhaven.com/a/brown_planks_04).

Poly Haven publica esses assets sob CC0 1.0 Universal; atribuição não é
obrigatória, mas os créditos são mantidos aqui. Nenhum plugin de terceiros foi
adicionado ao protótipo.

## Poly Pizza — licença CC0 1.0

- `assets/cow_quaternius_cc0.glb` — modelo animado **Cow**, criado por
  Quaternius e publicado como domínio público CC0.
  [Página do modelo](https://poly.pizza/m/26zM1outCr).
- `assets/shotgun_quaternius_cc0.glb` — modelo **Shotgun**, criado por
  Quaternius e publicado como domínio público CC0; mantido no projeto, mas
  substituído pelo revólver na cena do jogador.
  [Página do modelo](https://poly.pizza/m/ZmPTnh7njL).
- `assets/machete_creativetrio_cc0.glb` — modelo **Machete**, criado por
  CreativeTrio e publicado como domínio público CC0.
  [Página do modelo](https://poly.pizza/m/SMBU5kBYtZ).

## Poly Pizza — Creative Commons Attribution 3.0

- `assets/fps_arms_jtoastie_cc_by.glb` — **Rigged FPS Arms**, par de braços
  rigados criado por J-Toastie, sob CC BY 3.0. O modelo foi importado em GLB;
  foi substituído na cena atual pelas mãos animadas Kenney e permanece no projeto.
  [Página do modelo](https://poly.pizza/m/XdHWM8uSAO).

## Kenney — licença CC0 1.0

- `assets/kenney_car_kit/truck-flat.glb` — caminhonete do pacote **Car Kit**.
- `assets/kenney_protagonist/kenney_protagonist.glb` e
  `assets/kenney_protagonist/kenney_fps_arms.glb` — personagem completo,
  mãos e animações de repouso/corrida do pacote **Animated Characters
  Protagonists**. As mãos FPS são extraídas do mesmo rig do personagem.

Os dois pacotes foram criados por Kenney e estão sob CC0 1.0 Universal. Os
arquivos de licença originais estão junto aos assets em `assets/kenney_car_kit/`
e `assets/kenney_protagonist/`.
O motorista e as mãos em primeira pessoa usam os modelos Kenney. O som de motor
do epílogo reutiliza `assets/sounds/pickup_engine_loop.wav`.

## Quaternius — licença CC0 1.0

- `assets/animations/universal_animation_library/Unreal-Godot/UAL1_Standard.glb`
  — biblioteca de animações humanoides sem root motion. A versão Standard
  importada contém 43 clipes e usa o mesmo rig do pacote de personagens. O
  observador do milharal usa os clipes de repouso e corrida; o esqueleto
  humanoide do jogador também permanece compatível com a biblioteca.
- `assets/characters/universal_base_characters/models/` — modelos humanoides
  feminino e masculino do pacote Standard. O modelo masculino fornece o rig
  humanoide oculto do jogador e a malha do observador do milharal; os guardas
  agora usam modelos vestidos separados.
- `assets/stylized_nature_megakit/glTF/` — os 68 modelos da edição Standard;
  árvores mortas, samambaias, pedras e capins baixos do pacote são usados no
  pasto.

Os três pacotes são de Quaternius e estão sob CC0 1.0 Universal. Os arquivos de
licença originais foram preservados ao lado dos modelos.

## Asset fornecido pelo usuário — licença não verificada

- `assets/guns_low_poly/cold_python.blend` e
  `assets/guns_low_poly/cold_python_revolver.glb` — revólver exportado do
  arquivo Blender do pacote `Guns Low Poly` fornecido pelo usuário. O ZIP não
  trouxe documentação de licença; confirme os termos antes de redistribuir.
- ssets/guns_low_poly/rifle_akm.glb — rifle exportado no Blender a partir de km.blend, do mesmo pacote Guns Low Poly. O ZIP não trouxe documentação de licença.
- `assets/characters/ship_guards/Animated_Woman_Quaternius.glb` e
  `assets/characters/ship_guards/Adventurer_Quaternius.glb` — personagens
  vestidos e animados de Quaternius, fornecidos pelo usuário e usados nos
  encontros hostis. Os arquivos não vieram acompanhados de licença; confirme
  os termos e a atribuição exigida antes de redistribuir o jogo.

## Free Game Assets — licença CC0

Os modelos `atlantic_oak.glb`, `scots_pine.glb`, `marram_grass.glb`,
`rock_samphire.glb`, `wetland_reed_clump.glb`, `woodland_moss_cushion_cluster.glb`
e `timber_yard_fence.glb`, em `assets/freegameassets/`, são assets CC0 usados
na paisagem. `river_rock_kit.zip` também foi baixado sob CC0; permanece como
pacote-fonte no projeto.

## Voz local — Piper e Faber

- Piper TTS é executado localmente em
  `%LOCALAPPDATA%/Programs/Piper`; o projeto não envia texto para serviços remotos.
- `assets/voice_models/pt_BR-faber-medium.onnx` e sua configuração são o modelo
  Faber em português brasileiro, qualidade média. O cartão do modelo informa
  licença CC0 para o conjunto de dados.
  [Cartão do modelo](https://huggingface.co/rhasspy/piper-voices/tree/main/pt/pt_BR/faber/medium).

As falas da abertura estão em `assets/voices/intro_00.wav` até
`assets/voices/intro_05.wav`; os fragmentos do rádio estão em
`assets/voices/radio_00.wav` e `assets/voices/radio_01.wav`. Todas foram geradas
localmente com o mesmo modelo. As falas da abertura acompanham as legendas; os
fragmentos do rádio usam filtro e pausas para simular uma transmissão.

## Blender

O modelo 3D original e o rig do Pé de Lata foram montados no Blender 4.5 LTS
usando geometria procedural do projeto. O arquivo editável está em
`../FALSE_blender_source/pe_de_lata_animation.blend`; a cena Godot importa
`assets/pe_de_lata_animation.glb`, exportado pelo script
`tools/create_pe_de_lata_animation.py`. O GLB principal reúne os clipes de
descida, repouso, caminhada e golpe de aviso. O roteiro também exporta a ação
`FALSE_PeDeLata_WarningSwipe` isoladamente em
`assets/pe_de_lata_warning_attack.glb`. O golpe serve para afastar o jogador,
não representa uma tentativa de matá-lo.

O moinho de vento animado do pasto também foi modelado no Blender 4.5 LTS,
usando geometria procedural original. Seu arquivo-fonte está em
`../FALSE_blender_source/animated_windmill.blend`, gerado por
`tools/create_animated_windmill.py`; a cena Godot importa
`assets/animated_windmill.glb`, com o rotor em animação cíclica.

As árvores (`assets/tree_oak.glb` e `assets/tree_pine.glb`), o milho
(`assets/corn_stalk.glb`) e o visitante cinza (`assets/gray_alien.glb`) também
são modelos procedurais originais feitos no Blender 4.5 LTS. Seus fontes
editáveis estão em `../FALSE_blender_source/`; `tools/create_pasture_assets.py`
os recria. As árvores antigas permanecem como fontes, mas a paisagem ativa usa
modelos externos CC0. O milharal continua usando o modelo original e o efeito
de balanço por shader implementado no Godot.

A passada de arte arquitetônica também é original e procedural: `assets/farmhouse_facade.glb`,
`assets/grain_shed_facade.glb`, `assets/grain_silo_detail.glb` e
`assets/farmyard_props.glb` foram criados com Blender 4.5 LTS pelo script
`tools/create_farm_art_pass.py`. O projeto-fonte com os quatro modelos está em
`../FALSE_blender_source/farm_art_pass.blend`, acompanhado de uma prévia renderizada.
Esses modelos não dependem de downloads ou serviços externos.

As três artes do caderno (`assets/narrative/chapter_01_keyart.png` a
`chapter_03_keyart.png`) foram compostas no Blender 4.5 LTS usando capturas
renderizadas do próprio jogo e texto original. As cenas editáveis estão em
`../FALSE_blender_source/chapter_01_keyart.blend` a
`chapter_03_keyart.blend`; `tools/create_chapter_key_art.py` recria as artes.
Não são imagens geradas por IA nem incorporam assets externos adicionais.

## Som procedural

`assets/sounds/cow_moo.wav` é uma vocalização sintetizada para o protótipo, sem
sample externo. Pode ser recriada localmente com o script
`tools/generate_cow_moo.py` usando o Python incluído no Blender.
Os arquivos `pickup_engine_start.wav`, `pickup_engine_loop.wav`,
`night_field_ambience.wav`, `footstep_dirt.wav`, `footstep_grass.wav` e
`truck_door_clunk.wav` também são sintetizados localmente, sem samples externos,
por `tools/generate_scene_audio.py`.

## Horror SFX Volume 1 — Creative Commons Attribution 4.0

- `assets/sounds/horror_ufo_drone_01.wav` — **horror_01_drone_01**, de
  ObsidianX, incluído no pacote *Horror SFX Volume 1 - Drones 1 WAV*.
  Usado como zumbido espacial da nave; a licença do pacote exige atribuição.
  [Página do criador](https://obsydianx.itch.io/) ·
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Trilhas criadas pelo usuário

- `assets/music/horror_soundtrack_01.wav` — criada pelo usuário e convertida de
  Opus para PCM WAV para compatibilidade com Godot.
- `assets/music/cornfield_drones.mp3`, `assets/music/pulse_of_the_wild.mp3` e
  `assets/music/deep_space_signal.mp3` — geradas pelo usuário com o Suno e
  fornecidas em MP3. O plano usado e os direitos de redistribuição comercial
  ainda não foram confirmados; verifique os termos do Suno antes de publicar
  ou distribuir o jogo.

## Efeitos do Freesound fornecidos pelo usuário

- `assets/sounds/loud_gunshot.wav` — **loud gunshot**, de Peteguy, Freesound
  sound 161475. A descrição do autor solicita atribuição:
  [página do efeito](https://freesound.org/people/Peteguy/sounds/161475/).
  O tipo exato de licença não foi confirmado; verificar antes de redistribuir.
- `assets/sounds/melee_impact.wav` — **doorhit**, de tbone1999, Freesound
  sound 427563:
  [página do efeito](https://freesound.org/people/tbone1999/sounds/427563/).

## Geração de modelos Tripo

`tools/tripo_assets.json` mantém os prompts originais e
`tools/generate_tripo_assets.ps1` submete e baixa os modelos pela API Tripo
somente quando executado explicitamente com `-Submit`. A chave é solicitada
com entrada oculta e não é salva pelo script. O plano inclui Pé de Lata, o
visitante cinza, Marcos e a caminhonete; os GLBs gerados são gravados em
`assets/generated/tripo/`. Antes de redistribuir os modelos, verifique os
termos de uso e a licença aplicáveis à conta Tripo usada na geração.
Consulte a documentação oficial da [API Tripo](https://developers.tripo3d.ai/en/docs).

## Criaturas das hordas do milharal

- `assets/characters/horde/ensacado.glb` e `assets/characters/horde/remendado.glb` — adaptações no Blender do personagem **Skeleton** e de suas animações do pacote **LowPoly Animated Monsters**, de Quaternius, publicado sob CC0. Capuzes, lonas e materiais foram criados para FALSE. [Pacote original](https://opengameart.org/content/lowpoly-animated-monsters).