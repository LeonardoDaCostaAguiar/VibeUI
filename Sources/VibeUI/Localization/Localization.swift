import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case ptBR = "pt-BR"
    case en = "en"
    case es = "es"

    var id: String { rawValue }

    static func detectFromSystem() -> AppLanguage {
        let preferred = Locale.preferredLanguages.first?.lowercased() ?? "en"
        if preferred.hasPrefix("pt") {
            return .ptBR
        } else if preferred.hasPrefix("es") {
            return .es
        } else {
            return .en
        }
    }
}

enum L10n {
    private static let table: [String: [AppLanguage: String]] = [
        "app.tagline": [
            .ptBR: "Estúdio criativo de cores e movimento",
            .en: "Creative color and motion studio",
            .es: "Estudio creativo de color y movimiento"
        ],
        "app.toggle_theme": [
            .ptBR: "Alternar Aparência Clara/Escura",
            .en: "Toggle Light/Dark Appearance",
            .es: "Alternar Apariencia Clara/Oscura"
        ],
        "solid_bg.toggle": [
            .ptBR: "Fundo Sólido",
            .en: "Solid Background",
            .es: "Fondo Sólido"
        ],
        "solid_bg.color_picker": [
            .ptBR: "Cor de Fundo",
            .en: "Background Color",
            .es: "Color de Fondo"
        ],
        "tokens.title": [
            .ptBR: "TOKENS (%d)",
            .en: "TOKENS (%d)",
            .es: "TOKENS (%d)"
        ],
        "tokens.light_abbrev": [
            .ptBR: "Claro",
            .en: "Light",
            .es: "Claro"
        ],
        "tokens.dark_abbrev": [
            .ptBR: "Escuro",
            .en: "Dark",
            .es: "Oscuro"
        ],
        "tokens.reset": [
            .ptBR: "Restaurar Paleta Padrão",
            .en: "Reset Default Palette",
            .es: "Restaurar Paleta Predeterminada"
        ],
        "tokens.name_placeholder": [
            .ptBR: "Nome do token",
            .en: "Token name",
            .es: "Nombre del token"
        ],
        "action.extract_ai": [
            .ptBR: "Extrair Imagem",
            .en: "Extract Image",
            .es: "Extraer Imagen"
        ],
        "action.copy_code": [
            .ptBR: "Copiar Código",
            .en: "Copy Code",
            .es: "Copiar Código"
        ],
        "palette.subtitle": [
            .ptBR: "Comparação lado a lado do modo claro com o modo escuro • Referência perceptual OKLCH",
            .en: "Side-by-side Light Mode vs. Dark Mode • OKLCH perceptual reference",
            .es: "Comparación lado a lado del modo claro con el modo oscuro • Referencia perceptual OKLCH"
        ],
        "palette.generate_dark": [
            .ptBR: "Gerar escuro via OKLCH",
            .en: "Generate dark via OKLCH",
            .es: "Generar oscuro con OKLCH"
        ],
        "palette.generate_light": [
            .ptBR: "Gerar claro via OKLCH",
            .en: "Generate light via OKLCH",
            .es: "Generar claro con OKLCH"
        ],
        "palette.quick_palettes": [
            .ptBR: "PALETAS PRONTAS",
            .en: "QUICK PALETTES",
            .es: "PALETAS RÁPIDAS"
        ],
        "palette.preset.vice-city.description": [
            .ptBR: "Pôr do sol tropical em magenta, turquesa e coral: entretenimento, música, noite e lifestyle.",
            .en: "Tropical sunset in magenta, turquoise and coral: entertainment, music, nightlife and lifestyle.",
            .es: "Atardecer tropical en magenta, turquesa y coral: entretenimiento, música, noche y lifestyle."
        ],
        "palette.preset.vice-city-night.description": [
            .ptBR: "Noite violeta profunda com neon magenta e ciano: jogos, streaming, música eletrônica e vida noturna.",
            .en: "Deep violet night with magenta and cyan neon: games, streaming, electronic music and nightlife.",
            .es: "Noche violeta profunda con neón magenta y cian: juegos, streaming, música electrónica y vida nocturna."
        ],
        "palette.preset.ameixa-tinta.description": [
            .ptBR: "Editorial de ameixa, terracota e oliva para conteúdo, gastronomia e cultura",
            .en: "Plum, terracotta and olive editorial palette for content, food and culture",
            .es: "Editorial de ciruela, terracota y oliva para contenido, gastronomía y cultura"
        ],
        "palette.preset.mata-atlantica.description": [
            .ptBR: "Verde de floresta, casca e orquídea: sustentabilidade, saúde, natureza e produtos ao ar livre.",
            .en: "Forest green, bark and orchid: sustainability, health, nature and outdoor products.",
            .es: "Verde de selva, corteza y orquídea: sostenibilidad, salud, naturaleza y productos al aire libre."
        ],
        "palette.preset.mare-profunda.description": [
            .ptBR: "Oceano profundo com coral de recife: fintech, saúde, viagens e produtos de confiança.",
            .en: "Deep ocean with reef coral: fintech, health, travel and trust-driven products.",
            .es: "Océano profundo con coral de arrecife: fintech, salud, viajes y productos de confianza."
        ],
        "palette.preset.canyon-dusk.description": [
            .ptBR: "Areia, argila e céu de entardecer no deserto: viagens, fotografia, hospitalidade e aventura.",
            .en: "Sand, clay and dusk sky over the desert: travel, photography, hospitality and adventure.",
            .es: "Arena, arcilla y cielo del atardecer en el desierto: viajes, fotografía, hospitalidad y aventura."
        ],
        "palette.preset.mono-violeta.description": [
            .ptBR: "Monocromia violeta elegante e tecnológica: SaaS, IA, criatividade e ferramentas profissionais.",
            .en: "Elegant, tech-forward violet monochrome: SaaS, AI, creativity and professional tools.",
            .es: "Monocromía violeta elegante y tecnológica: SaaS, IA, creatividad y herramientas profesionales."
        ],
        "palette.preset.golden-noir.description": [
            .ptBR: "Preto quente, ouro antigo e bordô: luxo, hospitalidade, moda e produtos premium.",
            .en: "Warm black, antique gold and burgundy: luxury, hospitality, fashion and premium products.",
            .es: "Negro cálido, oro antiguo y burdeos: lujo, hospitalidad, moda y productos premium."
        ],
        "palette.preset.ardosia-prime.description": [
            .ptBR: "Grafite e ardósia com um toque de menta: dashboards executivos e ferramentas de trabalho com presença discreta.",
            .en: "Graphite and slate with a touch of mint: executive dashboards and work tools with quiet presence.",
            .es: "Grafito y pizarra con un toque de menta: paneles ejecutivos y herramientas de trabajo con presencia discreta."
        ],
        "palette.preset.cofre-azul.description": [
            .ptBR: "Azul-marinho profundo e ouro contido: fintech premium que transmite solidez sem gritar.",
            .en: "Deep navy and restrained gold: a premium fintech look that signals solidity without shouting.",
            .es: "Azul marino profundo y oro contenido: una fintech premium que transmite solidez sin gritar."
        ],
        "palette.preset.clinica-serena.description": [
            .ptBR: "Verde-azulado clínico aquecido por coral: saúde acolhedora, calma e humana.",
            .en: "Clinical teal warmed by coral: welcoming, calm, human healthcare.",
            .es: "Verde azulado clínico templado con coral: salud acogedora, calma y humana."
        ],
        "palette.preset.tinta-papel.description": [
            .ptBR: "Papel creme, tinta azul e vinho: editorial sofisticada para leitura longa e conteúdo sério.",
            .en: "Cream paper, blue ink and burgundy: sophisticated editorial for long reading and serious content.",
            .es: "Papel crema, tinta azul y burdeos: editorial sofisticada para lectura larga y contenido serio."
        ],
        "palette.preset.acesso-total.description": [
            .ptBR: "Contraste máximo com cor de verdade: serviços públicos e bancos para todas as idades, sem abrir mão de identidade.",
            .en: "Maximum contrast with real color: public services and banking for every age, without giving up identity.",
            .es: "Contraste máximo con color de verdad: servicios públicos y banca para todas las edades, sin renunciar a la identidad."
        ],
        "palette.preset.terra-firme.description": [
            .ptBR: "Terracota, oliva e âmbar: corporativo quente e sólido para agro, hospitalidade e negócios de raiz.",
            .en: "Terracotta, olive and amber: warm, solid corporate color for agribusiness, hospitality and rooted brands.",
            .es: "Terracota, oliva y ámbar: corporativo cálido y sólido para agro, hospitalidad y negocios con raíz."
        ],
        "palette.preset.prata-glacial.description": [
            .ptBR: "Gelo, prata e um fio de aurora violeta: tecnologia limpa e minimalista com assinatura própria.",
            .en: "Ice, silver and a thread of violet aurora: clean, minimalist tech with its own signature.",
            .es: "Hielo, plata y un hilo de aurora violeta: tecnología limpia y minimalista con firma propia."
        ],
        "surface.hierarchy_title": [
            .ptBR: "Hierarquia de Superfícies",
            .en: "Surface Hierarchy",
            .es: "Jerarquía de Superficies"
        ],
        "palette.code_title": [
            .ptBR: "Código SwiftUI — Paleta de Cores",
            .en: "SwiftUI Code — Color Palette",
            .es: "Código SwiftUI — Paleta de Colores"
        ],
        "palette.code_subtitle": [
            .ptBR: "Tokens adaptativos Light/Dark sincronizados",
            .en: "Synced Light/Dark adaptive tokens",
            .es: "Tokens adaptativos Light/Dark sincronizados"
        ],
        "palette.copy_palette": [
            .ptBR: "Copiar Paleta SwiftUI",
            .en: "Copy SwiftUI Palette",
            .es: "Copiar Paleta SwiftUI"
        ],
        "palette.toast_copied": [
            .ptBR: "Código SwiftUI da paleta copiado",
            .en: "SwiftUI palette code copied",
            .es: "Código SwiftUI de la paleta copiado"
        ],
        "palette.cat.all": [
            .ptBR: "Todos",
            .en: "All",
            .es: "Todos"
        ],
        "role.category.brand": [
            .ptBR: "Marca & Destaque",
            .en: "Brand & Accent",
            .es: "Marca y Acento"
        ],
        "role.category.surface": [
            .ptBR: "Superfícies",
            .en: "Surfaces",
            .es: "Superficies"
        ],
        "role.category.typography": [
            .ptBR: "Tipografia",
            .en: "Typography",
            .es: "Tipografía"
        ],
        "map.style.label": [
            .ptBR: "Estilo",
            .en: "Style",
            .es: "Estilo"
        ],
        "map.style.standard": [
            .ptBR: "Padrão",
            .en: "Standard",
            .es: "Estándar"
        ],
        "map.style.imagery": [
            .ptBR: "Satélite",
            .en: "Imagery",
            .es: "Satélite"
        ],
        "map.style.hybrid": [
            .ptBR: "Híbrido",
            .en: "Hybrid",
            .es: "Híbrido"
        ],
        "map.elevation_3d": [
            .ptBR: "Relevo 3D",
            .en: "3D Elevation",
            .es: "Relieve 3D"
        ],
        "map.user_pin": [
            .ptBR: "Pin do Usuário",
            .en: "User Pin",
            .es: "Marcador de Usuario"
        ],
        "map.lat": [
            .ptBR: "Lat",
            .en: "Lat",
            .es: "Lat"
        ],
        "map.lon": [
            .ptBR: "Lon",
            .en: "Lon",
            .es: "Lon"
        ],
        "map.go": [
            .ptBR: "Ir",
            .en: "Go",
            .es: "Ir"
        ],
        "map.pitch": [
            .ptBR: "Inclinação",
            .en: "Pitch",
            .es: "Inclinación"
        ],
        "map.heading": [
            .ptBR: "Direção",
            .en: "Heading",
            .es: "Rumbo"
        ],
        "map.distance": [
            .ptBR: "Distância",
            .en: "Distance",
            .es: "Distancia"
        ],
        "map.code_title": [
            .ptBR: "Código SwiftUI — MapKit 3D",
            .en: "SwiftUI Code — MapKit 3D",
            .es: "Código SwiftUI — MapKit 3D"
        ],
        "map.code_subtitle": [
            .ptBR: "Cena 3D com câmera e estilo configurados",
            .en: "3D scene with configured camera and style",
            .es: "Escena 3D con cámara y estilo configurados"
        ],
        "map.copy_code": [
            .ptBR: "Copiar Código MapKit",
            .en: "Copy MapKit Code",
            .es: "Copiar Código MapKit"
        ],
        "map.toast_copied": [
            .ptBR: "Código SwiftUI do MapKit copiado",
            .en: "SwiftUI MapKit code copied",
            .es: "Código SwiftUI de MapKit copiado"
        ],
        "icon.studio.title": [
            .ptBR: "Estúdio de Ícones iOS",
            .en: "iOS App Icon Studio",
            .es: "Estudio de Íconos iOS"
        ],
        "icon.studio.subtitle": [
            .ptBR: "Gere variantes Original, Dark e Tinted e exporte o conjunto macOS ou iOS",
            .en: "Generate Original, Dark and Tinted variants and export the macOS or iOS set",
            .es: "Genera variantes Original, Dark y Tinted y exporta el conjunto macOS o iOS"
        ],
        "icon.drop_zone.title": [
            .ptBR: "Arraste seu ícone PNG de 1024×1024 px aqui",
            .en: "Drop your 1024×1024 px PNG icon here",
            .es: "Arrastra tu ícono PNG de 1024×1024 px aquí"
        ],
        "icon.drop_zone.subtitle": [
            .ptBR: "Requisito obrigatório: formato PNG, resolução exata de 1024×1024 px e perfil sRGB",
            .en: "Required: PNG format, exact 1024×1024 px resolution, and sRGB color profile",
            .es: "Requerido: formato PNG, resolución exacta de 1024×1024 px y perfil de color sRGB"
        ],
        "icon.select_file": [
            .ptBR: "Selecionar Arquivo PNG",
            .en: "Select PNG File",
            .es: "Seleccionar Archivo PNG"
        ],
        "icon.variant.original": [
            .ptBR: "Original (1024×1024)",
            .en: "Original (1024×1024)",
            .es: "Original (1024×1024)"
        ],
        "icon.variant.dark": [
            .ptBR: "Dark (#151515–#252525)",
            .en: "Dark (#151515–#252525)",
            .es: "Dark (#151515–#252525)"
        ],
        "icon.variant.tinted": [
            .ptBR: "Tinted (Escala de Cinza)",
            .en: "Tinted (Grayscale)",
            .es: "Tinted (Escala de Grises)"
        ],
        "icon.export_set": [
            .ptBR: "Exportar conjunto de ícones",
            .en: "Export icon set",
            .es: "Exportar conjunto de iconos"
        ],
        "icon.export_macos": [
            .ptBR: "Conjunto macOS (ZIP)",
            .en: "macOS set (ZIP)",
            .es: "Conjunto macOS (ZIP)"
        ],
        "icon.export_ios": [
            .ptBR: "Conjunto iOS (ZIP)",
            .en: "iOS set (ZIP)",
            .es: "Conjunto iOS (ZIP)"
        ],
        "icon.save_png": [
            .ptBR: "Salvar PNG",
            .en: "Save PNG",
            .es: "Guardar PNG"
        ],
        "icon.toast.generated": [
            .ptBR: "Variantes de ícone geradas com sucesso",
            .en: "Icon variants generated successfully",
            .es: "Variantes de ícono generadas con éxito"
        ],
        "icon.toast.saved": [
            .ptBR: "%@ salvo com sucesso",
            .en: "%@ saved successfully",
            .es: "%@ guardado con éxito"
        ],
        "icon.error.invalid_data": [
            .ptBR: "Não foi possível decodificar os dados da imagem.",
            .en: "Unable to decode image data.",
            .es: "No se pudieron decodificar los datos de la imagen."
        ],
        "icon.error.not_png": [
            .ptBR: "O arquivo precisa ser um PNG válido (.png).",
            .en: "File must be a valid PNG (.png).",
            .es: "El archivo debe ser un PNG válido (.png)."
        ],
        "icon.error.dimensions": [
            .ptBR: "Dimensões inválidas (%d×%d px). O ícone deve ter exatamente 1024×1024 px.",
            .en: "Invalid dimensions (%d×%d px). Icon must be exactly 1024×1024 px.",
            .es: "Dimensiones no válidas (%d×%d px). El ícono debe medir exactamente 1024×1024 px."
        ],
        "icon.error.processing": [
            .ptBR: "Falha ao processar as variantes Dark e Tinted com CoreImage.",
            .en: "Failed to process Dark and Tinted variants with CoreImage.",
            .es: "Error al procesar las variantes Dark y Tinted con CoreImage."
        ],
        "export.title": [
            .ptBR: "Exportação de Código",
            .en: "Code Export",
            .es: "Exportación de Código"
        ],
        "export.subtitle": [
            .ptBR: "Paleta: %@ • Animação: %@ • Interação: %@",
            .en: "Palette: %@ • Animation: %@ • Interaction: %@",
            .es: "Paleta: %@ • Animación: %@ • Interacción: %@"
        ],
        "export.format": [
            .ptBR: "Formato",
            .en: "Format",
            .es: "Formato"
        ],
        "export.copy_format": [
            .ptBR: "Copiar %@",
            .en: "Copy %@",
            .es: "Copiar %@"
        ],
        "preview.iphone18": [
            .ptBR: "Prévia iPhone 18",
            .en: "iPhone 18 Preview",
            .es: "Vista Previa iPhone 18"
        ],
        "animations.library_title": [
            .ptBR: "Biblioteca de Animações",
            .en: "Animations Library",
            .es: "Biblioteca de Animaciones"
        ],
        "animations.tab.transitions": [
            .ptBR: "Transições",
            .en: "Transitions",
            .es: "Transiciones"
        ],
        "animations.code_title": [
            .ptBR: "Código SwiftUI — Animação",
            .en: "SwiftUI Code — Animation",
            .es: "Código SwiftUI — Animación"
        ],
        "animations.code_subtitle": [
            .ptBR: "Motor %@ • Pronta para copiar",
            .en: "%@ Engine • Ready to copy",
            .es: "Motor %@ • Lista para copiar"
        ],
        "animations.copy_code": [
            .ptBR: "Copiar Código SwiftUI",
            .en: "Copy SwiftUI Code",
            .es: "Copiar Código SwiftUI"
        ],
        "animations.toast_copied": [
            .ptBR: "Código SwiftUI da animação copiado",
            .en: "SwiftUI animation code copied",
            .es: "Código SwiftUI de la animación copiado"
        ],
        "animations.speed": [
            .ptBR: "Duração",
            .en: "Duration",
            .es: "Duración"
        ],
        "animations.catalog_title": [
            .ptBR: "Catálogo de Animações em Tela Cheia",
            .en: "Full-Screen Animations Catalog",
            .es: "Catálogo de Animaciones a Pantalla Completa"
        ],
        "animations.catalog_subtitle": [
            .ptBR: "Metal GPU, SpriteKit Physics, Core Animation, SceneKit 3D e SwiftUI Canvas",
            .en: "Metal GPU, SpriteKit Physics, Core Animation, SceneKit 3D & SwiftUI Canvas",
            .es: "Metal GPU, SpriteKit Physics, Core Animation, SceneKit 3D y SwiftUI Canvas"
        ],
        "animations.search": [
            .ptBR: "Buscar animação...",
            .en: "Search animation...",
            .es: "Buscar animación..."
        ],
        "animations.all_engines": [
            .ptBR: "Todos os Motores",
            .en: "All Engines",
            .es: "Todos los Motores"
        ],
        "animations.all_categories": [
            .ptBR: "Todas as Categorias",
            .en: "All Categories",
            .es: "Todas las Categorías"
        ],
        "transitions.cat.geometric": [
            .ptBR: "Geométricas",
            .en: "Geometric",
            .es: "Geométricas"
        ],
        "transitions.cat.swiftui_native": [
            .ptBR: "SwiftUI Nativo",
            .en: "SwiftUI Native",
            .es: "SwiftUI Nativo"
        ],
        "transitions.cat.perspective_3d": [
            .ptBR: "Perspectiva 3D",
            .en: "3D Perspective",
            .es: "Perspectiva 3D"
        ],
        "transitions.cat.physics_portal": [
            .ptBR: "Física & Portal",
            .en: "Physics & Portal",
            .es: "Física y Portal"
        ],
        "transitions.badge.swiftui": [
            .ptBR: "SwiftUI",
            .en: "SwiftUI",
            .es: "SwiftUI"
        ],
        "transitions.badge.3d": [
            .ptBR: "3D",
            .en: "3D",
            .es: "3D"
        ],
        "transitions.badge.mask": [
            .ptBR: "Máscara",
            .en: "Mask",
            .es: "Máscara"
        ],
        "transitions.badge.spring": [
            .ptBR: "Mola",
            .en: "Spring",
            .es: "Resorte"
        ],
        "transitions.iphone_preview": [
            .ptBR: "Prévia iPhone 18",
            .en: "iPhone 18 Preview",
            .es: "Vista Previa iPhone 18"
        ],
        "transitions.ref_prefix": [
            .ptBR: "Ref",
            .en: "Ref",
            .es: "Ref"
        ],
        "transitions.code_title": [
            .ptBR: "Código SwiftUI — Transição",
            .en: "SwiftUI Code — Transition",
            .es: "Código SwiftUI — Transición"
        ],
        "transitions.code_subtitle": [
            .ptBR: "Referência %@ • %@",
            .en: "Reference %@ • %@",
            .es: "Referencia %@ • %@"
        ],
        "transitions.toggle_action": [
            .ptBR: "Alternar Tela",
            .en: "Toggle Screen",
            .es: "Alternar Pantalla"
        ],
        "transitions.copy_code": [
            .ptBR: "Copiar Código SwiftUI",
            .en: "Copy SwiftUI Code",
            .es: "Copiar Código SwiftUI"
        ],
        "transitions.toast_copied": [
            .ptBR: "Código SwiftUI da transição copiado",
            .en: "SwiftUI transition code copied",
            .es: "Código SwiftUI de la transición copiado"
        ],
        "transitions.toggle_iphone_theme": [
            .ptBR: "Alternar Claro/Escuro no iPhone",
            .en: "Toggle Light/Dark on iPhone",
            .es: "Alternar Claro/Oscuro en iPhone"
        ],
        "transitions.replay": [
            .ptBR: "Repetir",
            .en: "Replay",
            .es: "Repetir"
        ],
        "transitions.catalog_subtitle": [
            .ptBR: "Transições nativas, 3D, geométricas e físicas para SwiftUI",
            .en: "Native, 3D, geometric, and physics transitions for SwiftUI",
            .es: "Transiciones nativas, 3D, geométricas y físicas para SwiftUI"
        ],
        "transitions.search": [
            .ptBR: "Buscar transição...",
            .en: "Search transition...",
            .es: "Buscar transición..."
        ],
        "transitions.all_categories": [
            .ptBR: "Todas as Categorias",
            .en: "All Categories",
            .es: "Todas las Categorías"
        ],
        "transitions.screen_a": [
            .ptBR: "TELA A",
            .en: "SCREEN A",
            .es: "PANTALLA A"
        ],
        "transitions.screen_b": [
            .ptBR: "TELA B",
            .en: "SCREEN B",
            .es: "PANTALLA B"
        ],
        "transitions.origin": [
            .ptBR: "Origem",
            .en: "Origin",
            .es: "Origen"
        ],
        "transitions.destination": [
            .ptBR: "Destino",
            .en: "Destination",
            .es: "Destino"
        ],
        "transitions.swap_colors": [
            .ptBR: "Inverter cores de origem e destino",
            .en: "Swap origin and destination colors",
            .es: "Invertir colores de origen y destino"
        ],
        "transitions.tap_to_b": [
            .ptBR: "Toque para ir à Tela B",
            .en: "Tap to go to Screen B",
            .es: "Toca para ir a la Pantalla B"
        ],
        "transitions.tap_to_a": [
            .ptBR: "Toque para voltar à Tela A",
            .en: "Tap to return to Screen A",
            .es: "Toca para volver a la Pantalla A"
        ],
        "transition.motion.pushLeading": [
            .ptBR: "Empurrar da Esquerda",
            .en: "Push from Leading",
            .es: "Empujar desde la Izquierda"
        ],
        "transition.motion.renewedSheetRise": [
            .ptBR: "Folha que Sobe com Mola",
            .en: "Sheet Rise with Spring",
            .es: "Hoja que Sube con Resorte"
        ],
        "transition.motion.renewedTabDrift": [
            .ptBR: "Troca de Aba com Deslize Curto",
            .en: "Tab Switch Short Drift",
            .es: "Cambio de Pestaña con Deslizamiento Corto"
        ],
        "transition.motion.moveEdgeTrailing": [
            .ptBR: "Mover da Borda Final",
            .en: "Move from Trailing Edge",
            .es: "Mover desde el Borde Final"
        ],
        "transition.motion.moveEdgeBottom": [
            .ptBR: "Mover da Borda Inferior",
            .en: "Move from Bottom Edge",
            .es: "Mover desde el Borde Inferior"
        ],
        "transition.motion.opacityCrossfade": [
            .ptBR: "Fusão por Opacidade",
            .en: "Opacity Crossfade",
            .es: "Fundido por Opacidad"
        ],
        "transition.motion.blurMaterialize": [
            .ptBR: "Materialização com Desfoque",
            .en: "Blur Materialize",
            .es: "Materialización con Desenfoque"
        ],
        "transition.motion.scaleCenterSpring": [
            .ptBR: "Escala com Mola no Centro",
            .en: "Spring Scale from Center",
            .es: "Escala con Resorte desde el Centro"
        ],
        "transition.motion.scaleBottomSheet": [
            .ptBR: "Folha Inferior em Escala",
            .en: "Bottom Sheet Scale",
            .es: "Escala de Hoja Inferior"
        ],
        "transition.motion.asymmetricNavigation": [
            .ptBR: "Navegação Assimétrica",
            .en: "Asymmetric Navigation",
            .es: "Navegación Asimétrica"
        ],
        "transition.motion.renewedOnboardingPage": [
            .ptBR: "Página de Onboarding em Avanço",
            .en: "Onboarding Page Advance",
            .es: "Página de Onboarding en Avance"
        ],
        "transition.motion.renewedTopBannerDrop": [
            .ptBR: "Banner que Desce do Topo",
            .en: "Top Banner Drop",
            .es: "Banner que Baja desde Arriba"
        ],
        "transition.motion.renewedToastFloatUp": [
            .ptBR: "Toast Flutuante",
            .en: "Floating Toast",
            .es: "Toast Flotante"
        ],
        "transition.motion.renewedPopoverFromCorner": [
            .ptBR: "Popover a partir do Canto",
            .en: "Popover from the Corner",
            .es: "Popover desde la Esquina"
        ],
        "transition.motion.renewedSideDrawer": [
            .ptBR: "Gaveta Lateral Parcial",
            .en: "Partial Side Drawer",
            .es: "Cajón Lateral Parcial"
        ],
        "transition.motion.renewedContentCardLift": [
            .ptBR: "Cartão que Eleva com Sombra",
            .en: "Card Lift with Shadow",
            .es: "Tarjeta que se Eleva con Sombra"
        ],
        "transition.motion.renewedDetailZoomSettle": [
            .ptBR: "Detalhe que Assenta do Zoom",
            .en: "Detail Zoom Settle",
            .es: "Detalle que se Asienta desde el Zoom"
        ],
        "transition.motion.renewedMiniplayerExpand": [
            .ptBR: "Miniplayer que Expande",
            .en: "Expanding Miniplayer",
            .es: "Miniplayer que se Expande"
        ],
        "transition.motion.renewedCardClipExpand": [
            .ptBR: "Cartão Expande pelo Recorte",
            .en: "Card Expands by Clipping",
            .es: "Tarjeta que se Expande por Recorte"
        ],
        "transition.motion.irisCircleExpand": [
            .ptBR: "Expansão de Íris Circular",
            .en: "Circle Iris Expand",
            .es: "Expansión de Iris Circular"
        ],
        "transition.motion.renewedListRowReveal": [
            .ptBR: "Linha de Lista Revelada",
            .en: "List Row Reveal",
            .es: "Fila de Lista Revelada"
        ],
        "transition.motion.renewedSearchResultsReveal": [
            .ptBR: "Busca Revela Resultados",
            .en: "Search Reveals Results",
            .es: "La Búsqueda Revela Resultados"
        ],
        "transition.motion.curtainRevealTop": [
            .ptBR: "Cortina Revelada do Topo",
            .en: "Curtain Reveal from Top",
            .es: "Cortina Revelada desde Arriba"
        ],
        "transition.motion.renewedContentColorize": [
            .ptBR: "Conteúdo Ganha Cor",
            .en: "Content Gains Color",
            .es: "El Contenido Gana Color"
        ],
        "transition.motion.renewedCardStackAdvance": [
            .ptBR: "Pilha de Cartões Avança",
            .en: "Card Stack Advance",
            .es: "Pila de Tarjetas Avanza"
        ],
        "transition.motion.renewedPaywallSheetTilt": [
            .ptBR: "Folha de Paywall com Inclinação Sutil",
            .en: "Paywall Sheet with Subtle Tilt",
            .es: "Hoja de Paywall con Inclinación Sutil"
        ],
        "transition.motion.renewedFormStepRise": [
            .ptBR: "Etapa de Formulário Sobe",
            .en: "Form Step Rises",
            .es: "Paso de Formulario Sube"
        ],
        "transition.motion.parallaxDepthPush": [
            .ptBR: "Empurrão de Profundidade",
            .en: "Parallax Depth Push",
            .es: "Empuje de Profundidad con Parallax"
        ],
        "transition.motion.renewedLiveBarExpand": [
            .ptBR: "Barra Viva Expande do Topo",
            .en: "Live Bar Expands from Top",
            .es: "Barra Viva se Expande desde Arriba"
        ],
        "transition.motion.glassMorphDissolve": [
            .ptBR: "Dissolução de Vidro",
            .en: "Glass Morph Dissolve",
            .es: "Disolución de Vidrio"
        ],
        "transition.01.title": [
            .ptBR: "Empurrar da Esquerda",
            .en: "Push from Leading",
            .es: "Empujar desde la Izquierda"
        ],
        "transition.01.subtitle": [
            .ptBR: "A tela entra empurrada a partir da borda esquerda.",
            .en: "The screen slides in pushed from the leading edge.",
            .es: "La pantalla entra empujada desde el borde izquierdo."
        ],
        "transition.02.title": [
            .ptBR: "Folha que Sobe com Mola",
            .en: "Sheet Rise with Spring",
            .es: "Hoja que Sube con Resorte"
        ],
        "transition.02.subtitle": [
            .ptBR: "Modal sobe da base com cantos superiores arredondados e mola suave.",
            .en: "Modal rises from the bottom with rounded top corners and a soft spring.",
            .es: "El modal sube desde la base con esquinas superiores redondeadas y un resorte suave."
        ],
        "transition.03.title": [
            .ptBR: "Troca de Aba com Deslize Curto",
            .en: "Tab Switch Short Drift",
            .es: "Cambio de Pestaña con Deslizamiento Corto"
        ],
        "transition.03.subtitle": [
            .ptBR: "Conteúdo desliza só 7% da largura com fade, com direção coerente na ida e na volta.",
            .en: "Content drifts only 7% of its width with a fade, keeping a consistent direction both ways.",
            .es: "El contenido se desliza solo el 7% de su ancho con fundido, con dirección coherente en ambos sentidos."
        ],
        "transition.04.title": [
            .ptBR: "Mover da Borda Final",
            .en: "Move from Trailing Edge",
            .es: "Mover desde el Borde Final"
        ],
        "transition.04.subtitle": [
            .ptBR: "A tela entra pela borda final com fade de opacidade.",
            .en: "The screen enters from the trailing edge with an opacity fade.",
            .es: "La pantalla entra por el borde final con fundido de opacidad."
        ],
        "transition.05.title": [
            .ptBR: "Mover da Borda Inferior",
            .en: "Move from Bottom Edge",
            .es: "Mover desde el Borde Inferior"
        ],
        "transition.05.subtitle": [
            .ptBR: "A tela entra pela borda inferior com fade de opacidade.",
            .en: "The screen enters from the bottom edge with an opacity fade.",
            .es: "La pantalla entra por el borde inferior con fundido de opacidad."
        ],
        "transition.06.title": [
            .ptBR: "Fusão por Opacidade",
            .en: "Opacity Crossfade",
            .es: "Fundido por Opacidad"
        ],
        "transition.06.subtitle": [
            .ptBR: "Troca suave de telas apenas com opacidade.",
            .en: "Smooth screen swap using opacity only.",
            .es: "Cambio suave de pantallas solo con opacidad."
        ],
        "transition.07.title": [
            .ptBR: "Materialização com Desfoque",
            .en: "Blur Materialize",
            .es: "Materialización con Desenfoque"
        ],
        "transition.07.subtitle": [
            .ptBR: "A tela surge do desfoque até ficar nítida.",
            .en: "The screen emerges from blur into sharp focus.",
            .es: "La pantalla surge del desenfoque hasta quedar nítida."
        ],
        "transition.08.title": [
            .ptBR: "Escala com Mola no Centro",
            .en: "Spring Scale from Center",
            .es: "Escala con Resorte desde el Centro"
        ],
        "transition.08.subtitle": [
            .ptBR: "A tela cresce do centro com efeito de mola.",
            .en: "The screen grows from the center with a spring effect.",
            .es: "La pantalla crece desde el centro con efecto de resorte."
        ],
        "transition.09.title": [
            .ptBR: "Folha Inferior em Escala",
            .en: "Bottom Sheet Scale",
            .es: "Escala de Hoja Inferior"
        ],
        "transition.09.subtitle": [
            .ptBR: "A tela surge em escala a partir da base, como uma folha inferior.",
            .en: "The screen scales up from the base like a bottom sheet.",
            .es: "La pantalla surge en escala desde la base, como una hoja inferior."
        ],
        "transition.10.title": [
            .ptBR: "Navegação Assimétrica",
            .en: "Asymmetric Navigation",
            .es: "Navegación Asimétrica"
        ],
        "transition.10.subtitle": [
            .ptBR: "Entrada pela direita e saída em escala, como na navegação.",
            .en: "Enter from the right and exit scaled down, like a navigation push.",
            .es: "Entrada por la derecha y salida en escala, como en la navegación."
        ],
        "transition.11.title": [
            .ptBR: "Página de Onboarding em Avanço",
            .en: "Onboarding Page Advance",
            .es: "Página de Onboarding en Avance"
        ],
        "transition.11.subtitle": [
            .ptBR: "Nova página entra pela direita em largura total e a anterior sai pela esquerda.",
            .en: "New page enters from the right at full width while the previous exits left.",
            .es: "La página nueva entra por la derecha a ancho completo y la anterior sale por la izquierda."
        ],
        "transition.12.title": [
            .ptBR: "Banner que Desce do Topo",
            .en: "Top Banner Drop",
            .es: "Banner que Baja desde Arriba"
        ],
        "transition.12.subtitle": [
            .ptBR: "Banner desce a própria altura a partir do topo com mola e leve acomodação.",
            .en: "Banner drops its own height from the top with a spring and a slight settle.",
            .es: "El banner baja su propia altura desde arriba con resorte y un leve asentamiento."
        ],
        "transition.13.title": [
            .ptBR: "Toast Flutuante",
            .en: "Floating Toast",
            .es: "Toast Flotante"
        ],
        "transition.13.subtitle": [
            .ptBR: "Toast sobe curta distância da base, cresce a partir da borda inferior e some pelo mesmo caminho.",
            .en: "Toast floats a short distance from the bottom, scaling from its bottom edge.",
            .es: "El toast sube una distancia corta desde la base, creciendo desde su borde inferior."
        ],
        "transition.14.title": [
            .ptBR: "Popover a partir do Canto",
            .en: "Popover from the Corner",
            .es: "Popover desde la Esquina"
        ],
        "transition.14.subtitle": [
            .ptBR: "Painel cresce a partir do canto superior direito, onde fica o botão que o abriu.",
            .en: "Panel grows from the top trailing corner, where its trigger button lives.",
            .es: "El panel crece desde la esquina superior derecha, donde está el botón que lo abrió."
        ],
        "transition.15.title": [
            .ptBR: "Gaveta Lateral Parcial",
            .en: "Partial Side Drawer",
            .es: "Cajón Lateral Parcial"
        ],
        "transition.15.subtitle": [
            .ptBR: "Painel lateral entra da esquerda ocupando 86% da largura e deixa o fundo visível.",
            .en: "Side panel slides in from the left covering 86% of the width, background still visible.",
            .es: "El panel lateral entra desde la izquierda ocupando el 86% del ancho, con el fondo visible."
        ],
        "transition.16.title": [
            .ptBR: "Cartão que Eleva com Sombra",
            .en: "Card Lift with Shadow",
            .es: "Tarjeta que se Eleva con Sombra"
        ],
        "transition.16.subtitle": [
            .ptBR: "Cartão de conteúdo sobe, ganha sombra e assenta ao sair do estado vazio.",
            .en: "Content card rises, gains shadow and settles as it leaves the empty state.",
            .es: "La tarjeta de contenido sube, gana sombra y se asienta al salir del estado vacío."
        ],
        "transition.17.title": [
            .ptBR: "Detalhe que Assenta do Zoom",
            .en: "Detail Zoom Settle",
            .es: "Detalle que se Asienta desde el Zoom"
        ],
        "transition.17.subtitle": [
            .ptBR: "Detalhe entra 10% maior e desacelera até o tamanho final, como foto que abre.",
            .en: "Detail enters 10% larger and decelerates to its final size, like a photo opening.",
            .es: "El detalle entra un 10% más grande y desacelera hasta su tamaño final, como una foto que se abre."
        ],
        "transition.18.title": [
            .ptBR: "Miniplayer que Expande",
            .en: "Expanding Miniplayer",
            .es: "Miniplayer que se Expande"
        ],
        "transition.18.subtitle": [
            .ptBR: "Player cresce a partir da base enquanto os cantos arredondados se abrem.",
            .en: "Player grows from the bottom edge while its rounded corners open up.",
            .es: "El reproductor crece desde la base mientras sus esquinas redondeadas se abren."
        ],
        "transition.19.title": [
            .ptBR: "Cartão Expande pelo Recorte",
            .en: "Card Expands by Clipping",
            .es: "Tarjeta que se Expande por Recorte"
        ],
        "transition.19.subtitle": [
            .ptBR: "Janela arredondada se abre a partir do centro revelando o detalhe sem mover o conteúdo.",
            .en: "Rounded window opens from the center revealing the detail without moving content.",
            .es: "La ventana redondeada se abre desde el centro revelando el detalle sin mover el contenido."
        ],
        "transition.20.title": [
            .ptBR: "Expansão de Íris Circular",
            .en: "Circle Iris Expand",
            .es: "Expansión de Iris Circular"
        ],
        "transition.20.subtitle": [
            .ptBR: "Um círculo de íris se expande do centro para revelar a tela.",
            .en: "An iris circle expands from the center to reveal the screen.",
            .es: "Un círculo de iris se expande desde el centro para revelar la pantalla."
        ],
        "transition.21.title": [
            .ptBR: "Linha de Lista Revelada",
            .en: "List Row Reveal",
            .es: "Fila de Lista Revelada"
        ],
        "transition.21.subtitle": [
            .ptBR: "Altura da linha se abre de cima para baixo por recorte, sem esmagar o texto.",
            .en: "Row height opens top to bottom by clipping, without squashing the text.",
            .es: "La altura de la fila se abre de arriba abajo por recorte, sin aplastar el texto."
        ],
        "transition.22.title": [
            .ptBR: "Busca Revela Resultados",
            .en: "Search Reveals Results",
            .es: "La Búsqueda Revela Resultados"
        ],
        "transition.22.subtitle": [
            .ptBR: "Resultados aparecem de cima para baixo com borda suave de máscara em degradê.",
            .en: "Results appear top to bottom behind a soft gradient mask edge.",
            .es: "Los resultados aparecen de arriba abajo tras un borde suave de máscara en degradado."
        ],
        "transition.23.title": [
            .ptBR: "Cortina Revelada do Topo",
            .en: "Curtain Reveal from Top",
            .es: "Cortina Revelada desde Arriba"
        ],
        "transition.23.subtitle": [
            .ptBR: "Uma cortina sobe a partir do topo revelando a tela.",
            .en: "A curtain rises from the top revealing the screen.",
            .es: "Una cortina sube desde arriba revelando la pantalla."
        ],
        "transition.24.title": [
            .ptBR: "Conteúdo Ganha Cor",
            .en: "Content Gains Color",
            .es: "El Contenido Gana Color"
        ],
        "transition.24.subtitle": [
            .ptBR: "Mídia entra dessaturada e ganha cor plena ao assentar, do vazio ao conteúdo.",
            .en: "Media enters desaturated and gains full color as it settles, from empty state to content.",
            .es: "El contenido entra desaturado y gana color pleno al asentarse, del vacío al contenido."
        ],
        "transition.25.title": [
            .ptBR: "Pilha de Cartões Avança",
            .en: "Card Stack Advance",
            .es: "Pila de Tarjetas Avanza"
        ],
        "transition.25.subtitle": [
            .ptBR: "Cartão seguinte entra inclinado pela direita e o anterior sai inclinado pela esquerda.",
            .en: "Next card enters tilted from the right while the previous exits tilted left.",
            .es: "La tarjeta siguiente entra inclinada por la derecha y la anterior sale inclinada por la izquierda."
        ],
        "transition.26.title": [
            .ptBR: "Folha de Paywall com Inclinação Sutil",
            .en: "Paywall Sheet with Subtle Tilt",
            .es: "Hoja de Paywall con Inclinación Sutil"
        ],
        "transition.26.subtitle": [
            .ptBR: "Folha sobe uma distância curta inclinando 7 graus no eixo X até assentar plana.",
            .en: "Sheet rises a short distance tilting 7 degrees on the X axis until it settles flat.",
            .es: "La hoja sube una distancia corta inclinándose 7 grados en el eje X hasta asentarse plana."
        ],
        "transition.27.title": [
            .ptBR: "Etapa de Formulário Sobe",
            .en: "Form Step Rises",
            .es: "Paso de Formulario Sube"
        ],
        "transition.27.subtitle": [
            .ptBR: "Nova etapa entra subindo 10% da altura e a anterior sai para cima, fluxo vertical.",
            .en: "New step rises in by 10% of its height while the previous exits upward.",
            .es: "El paso nuevo entra subiendo el 10% de su altura y el anterior sale hacia arriba."
        ],
        "transition.28.title": [
            .ptBR: "Empurrão de Profundidade",
            .en: "Parallax Depth Push",
            .es: "Empuje de Profundidad con Parallax"
        ],
        "transition.28.subtitle": [
            .ptBR: "Entrada com deslocamento e saída em profundidade com parallax.",
            .en: "Entry with offset and exit in depth with parallax.",
            .es: "Entrada con desplazamiento y salida en profundidad con parallax."
        ],
        "transition.29.title": [
            .ptBR: "Barra Viva Expande do Topo",
            .en: "Live Bar Expands from Top",
            .es: "Barra Viva se Expande desde Arriba"
        ],
        "transition.29.subtitle": [
            .ptBR: "Barra de status cresce a partir do centro do topo com cantos arredondados se abrindo.",
            .en: "Status bar grows from the top center while its rounded corners open up.",
            .es: "La barra de estado crece desde el centro superior mientras sus esquinas redondeadas se abren."
        ],
        "transition.30.title": [
            .ptBR: "Dissolução de Vidro",
            .en: "Glass Morph Dissolve",
            .es: "Disolución de Vidrio"
        ],
        "transition.30.subtitle": [
            .ptBR: "A tela se dissolve com desfoque de vidro e leve escala.",
            .en: "The screen dissolves with glass blur and a slight scale.",
            .es: "La pantalla se disuelve con desenfoque de vidrio y una leve escala."
        ],
        "transition.motion.centuryNavPushDepth": [
            .ptBR: "Empurrão com Profundidade e Parallax",
            .en: "Navigation Push with Parallax Depth",
            .es: "Empuje con Profundidad y Parallax"
        ],
        "transition.31.title": [
            .ptBR: "Empurrão com Profundidade e Parallax",
            .en: "Navigation Push with Parallax Depth",
            .es: "Empuje con Profundidad y Parallax"
        ],
        "transition.31.subtitle": [
            .ptBR: "A tela nova entra inteira e a anterior recua 28% encolhendo e escurecendo.",
            .en: "The new screen enters fully while the previous recedes 28%, shrinking and dimming.",
            .es: "La pantalla nueva entra completa y la anterior retrocede un 28%, encogiendo y oscureciendo."
        ],
        "transition.motion.centuryStackParentRecede": [
            .ptBR: "Pilha com Pai Recuando",
            .en: "Stack with Receding Parent",
            .es: "Pila con Padre Retrocediendo"
        ],
        "transition.32.title": [
            .ptBR: "Pilha com Pai Recuando",
            .en: "Stack with Receding Parent",
            .es: "Pila con Padre Retrocediendo"
        ],
        "transition.32.subtitle": [
            .ptBR: "A tela filha nasce quase no lugar e o pai recua com desfoque e escurecimento.",
            .en: "The child screen settles in place while the parent recedes with blur and dimming.",
            .es: "La pantalla hija se asienta en su lugar y el padre retrocede con desenfoque y oscurecimiento."
        ],
        "transition.motion.centuryDrillDownRadiusZoom": [
            .ptBR: "Zoom de Detalhe com Raio",
            .en: "Drill-Down Zoom with Corner Radius",
            .es: "Zoom de Detalle con Radio"
        ],
        "transition.33.title": [
            .ptBR: "Zoom de Detalhe com Raio",
            .en: "Drill-Down Zoom with Corner Radius",
            .es: "Zoom de Detalle con Radio"
        ],
        "transition.33.subtitle": [
            .ptBR: "O detalhe cresce de 82% com cantos de cartão que se abrem até a tela cheia.",
            .en: "The detail grows from 82% with card corners opening into full screen.",
            .es: "El detalle crece desde el 82% con esquinas de tarjeta que se abren a pantalla completa."
        ],
        "transition.motion.centurySiblingBlurSlide": [
            .ptBR: "Irmãos com Deslize e Desfoque",
            .en: "Sibling Swap with Blur Slide",
            .es: "Hermanos con Deslizamiento y Desenfoque"
        ],
        "transition.34.title": [
            .ptBR: "Irmãos com Deslize e Desfoque",
            .en: "Sibling Swap with Blur Slide",
            .es: "Hermanos con Deslizamiento y Desenfoque"
        ],
        "transition.34.subtitle": [
            .ptBR: "Telas irmãs trocam com deslize curto de 18% e desfoque nas duas pontas.",
            .en: "Sibling screens swap with a short 18% slide and blur at both ends.",
            .es: "Pantallas hermanas cambian con un deslizamiento corto del 18% y desenfoque en ambos extremos."
        ],
        "transition.motion.centurySplitDetailWipe": [
            .ptBR: "Detalhe Revelado por Recorte",
            .en: "Split Detail Revealed by Clip",
            .es: "Detalle Revelado por Recorte"
        ],
        "transition.35.title": [
            .ptBR: "Detalhe Revelado por Recorte",
            .en: "Split Detail Revealed by Clip",
            .es: "Detalle Revelado por Recorte"
        ],
        "transition.35.subtitle": [
            .ptBR: "O detalhe se revela por recorte da esquerda para a direita, conteúdo parado.",
            .en: "The detail is revealed by a left-to-right clip while content stays still.",
            .es: "El detalle se revela por recorte de izquierda a derecha, contenido quieto."
        ],
        "transition.motion.centuryInspectorPanelIn": [
            .ptBR: "Inspetor Lateral com Sombra",
            .en: "Inspector Panel with Shadow",
            .es: "Inspector Lateral con Sombra"
        ],
        "transition.36.title": [
            .ptBR: "Inspetor Lateral com Sombra",
            .en: "Inspector Panel with Shadow",
            .es: "Inspector Lateral con Sombra"
        ],
        "transition.36.subtitle": [
            .ptBR: "Painel entra pela direita com cantos esquerdos arredondados e sombra que cresce.",
            .en: "Panel enters from the trailing side with rounded leading corners and growing shadow.",
            .es: "El panel entra por la derecha con esquinas izquierdas redondeadas y sombra creciente."
        ],
        "transition.motion.centuryCoverBloomRise": [
            .ptBR: "Cobertura que Floresce da Base",
            .en: "Full Cover Blooming from Bottom",
            .es: "Cobertura que Florece desde la Base"
        ],
        "transition.37.title": [
            .ptBR: "Cobertura que Floresce da Base",
            .en: "Full Cover Blooming from Bottom",
            .es: "Cobertura que Florece desde la Base"
        ],
        "transition.37.subtitle": [
            .ptBR: "A cobertura nasce da base a 90% com raio grande e assenta em tela cheia.",
            .en: "The cover blooms from the bottom at 90% with a large radius and settles full screen.",
            .es: "La cobertura florece desde la base al 90% con radio grande y se asienta a pantalla completa."
        ],
        "transition.motion.centuryPopPreviewSettle": [
            .ptBR: "Prévia de Voltar que Assenta",
            .en: "Back Preview That Settles",
            .es: "Vista de Volver que se Asienta"
        ],
        "transition.38.title": [
            .ptBR: "Prévia de Voltar que Assenta",
            .en: "Back Preview That Settles",
            .es: "Vista de Volver que se Asienta"
        ],
        "transition.38.subtitle": [
            .ptBR: "A tela anterior aparece menor, arredondada e escurecida, depois assenta plana.",
            .en: "The previous screen appears smaller, rounded and dimmed, then settles flat.",
            .es: "La pantalla anterior aparece menor, redondeada y oscurecida, luego se asienta plana."
        ],
        "transition.motion.centuryAlertScaleSettle": [
            .ptBR: "Alerta que Assenta em Escala",
            .en: "Alert Settling in Scale",
            .es: "Alerta que se Asienta en Escala"
        ],
        "transition.39.title": [
            .ptBR: "Alerta que Assenta em Escala",
            .en: "Alert Settling in Scale",
            .es: "Alerta que se Asienta en Escala"
        ],
        "transition.39.subtitle": [
            .ptBR: "O alerta cresce de 86% com sombra profunda e leve overshoot da mola.",
            .en: "The alert grows from 86% with a deep shadow and a slight spring overshoot.",
            .es: "La alerta crece desde el 86% con sombra profunda y leve overshoot del resorte."
        ],
        "transition.motion.centuryActionSheetStackRise": [
            .ptBR: "Folha de Ações Empilhada",
            .en: "Stacked Action Sheet Rise",
            .es: "Hoja de Acciones Apilada"
        ],
        "transition.40.title": [
            .ptBR: "Folha de Ações Empilhada",
            .en: "Stacked Action Sheet Rise",
            .es: "Hoja de Acciones Apilada"
        ],
        "transition.40.subtitle": [
            .ptBR: "A folha sobe inteira encolhendo levemente, com sombra projetada para cima.",
            .en: "The sheet rises fully while slightly shrinking, casting its shadow upward.",
            .es: "La hoja sube completa encogiendo levemente, con sombra proyectada hacia arriba."
        ],
        "transition.motion.centuryDetentStretchExpand": [
            .ptBR: "Expansão de Detent Vertical",
            .en: "Detent Stretch Expansion",
            .es: "Expansión de Detent Vertical"
        ],
        "transition.41.title": [
            .ptBR: "Expansão de Detent Vertical",
            .en: "Detent Stretch Expansion",
            .es: "Expansión de Detent Vertical"
        ],
        "transition.41.subtitle": [
            .ptBR: "A folha estica na vertical a partir da base, do detent médio ao grande.",
            .en: "The sheet stretches vertically from the bottom, from medium to large detent.",
            .es: "La hoja se estira en vertical desde la base, del detent medio al grande."
        ],
        "transition.motion.centuryPopoverArrowGrow": [
            .ptBR: "Popover que Cresce da Seta",
            .en: "Popover Growing from Its Arrow",
            .es: "Popover que Crece desde su Flecha"
        ],
        "transition.42.title": [
            .ptBR: "Popover que Cresce da Seta",
            .en: "Popover Growing from Its Arrow",
            .es: "Popover que Crece desde su Flecha"
        ],
        "transition.42.subtitle": [
            .ptBR: "O popover cresce de 58% ancorado no topo, onde a seta aponta para o botão.",
            .en: "The popover grows from 58% anchored at the top, where its arrow points to the button.",
            .es: "El popover crece desde el 58% anclado arriba, donde su flecha apunta al botón."
        ],
        "transition.motion.centuryContextMenuLift": [
            .ptBR: "Menu Contextual que Levanta",
            .en: "Context Menu Lift",
            .es: "Menú Contextual que se Levanta"
        ],
        "transition.43.title": [
            .ptBR: "Menu Contextual que Levanta",
            .en: "Context Menu Lift",
            .es: "Menú Contextual que se Levanta"
        ],
        "transition.43.subtitle": [
            .ptBR: "O menu levanta do objeto pressionado ganhando sombra e brilho.",
            .en: "The menu lifts off the pressed object gaining shadow and brightness.",
            .es: "El menú se levanta del objeto presionado ganando sombra y brillo."
        ],
        "transition.motion.centuryShareSheetBlurRise": [
            .ptBR: "Folha de Compartilhar com Desfoque",
            .en: "Share Sheet Blur Rise",
            .es: "Hoja de Compartir con Desenfoque"
        ],
        "transition.44.title": [
            .ptBR: "Folha de Compartilhar com Desfoque",
            .en: "Share Sheet Blur Rise",
            .es: "Hoja de Compartir con Desenfoque"
        ],
        "transition.44.subtitle": [
            .ptBR: "A folha materializa com desfoque e escala curta, sem deslize longo.",
            .en: "The sheet materializes with blur and a short scale, no long slide.",
            .es: "La hoja se materializa con desenfoque y escala corta, sin deslizamiento largo."
        ],
        "transition.motion.centuryDialogDropSettle": [
            .ptBR: "Diálogo que Cai e Assenta",
            .en: "Dialog Dropping and Settling",
            .es: "Diálogo que Cae y se Asienta"
        ],
        "transition.45.title": [
            .ptBR: "Diálogo que Cai e Assenta",
            .en: "Dialog Dropping and Settling",
            .es: "Diálogo que Cae y se Asienta"
        ],
        "transition.45.subtitle": [
            .ptBR: "O diálogo cai 20% da altura e assenta com mola subamortecida.",
            .en: "The dialog drops 20% of its height and settles on an underdamped spring.",
            .es: "El diálogo cae 20% de su altura y se asienta con resorte subamortiguado."
        ],
        "transition.motion.centuryBottomBarClipReveal": [
            .ptBR: "Barra Inferior Revelada por Recorte",
            .en: "Bottom Bar Clip Reveal",
            .es: "Barra Inferior Revelada por Recorte"
        ],
        "transition.46.title": [
            .ptBR: "Barra Inferior Revelada por Recorte",
            .en: "Bottom Bar Clip Reveal",
            .es: "Barra Inferior Revelada por Recorte"
        ],
        "transition.46.subtitle": [
            .ptBR: "A barra se revela de baixo para cima por recorte, conteúdo deslizando dentro.",
            .en: "The bar reveals bottom-up by clip, content sliding inside the window.",
            .es: "La barra se revela de abajo hacia arriba por recorte, contenido deslizando dentro."
        ],
        "transition.motion.centuryTabFadeScale": [
            .ptBR: "Aba com Fade e Escala Mínima",
            .en: "Tab Fade with Minimal Scale",
            .es: "Pestaña con Fundido y Escala Mínima"
        ],
        "transition.47.title": [
            .ptBR: "Aba com Fade e Escala Mínima",
            .en: "Tab Fade with Minimal Scale",
            .es: "Pestaña con Fundido y Escala Mínima"
        ],
        "transition.47.subtitle": [
            .ptBR: "A aba troca só com fade, escala de 98,5% e leve escurecimento.",
            .en: "The tab swaps with fade only, 98.5% scale and a slight dim.",
            .es: "La pestaña cambia solo con fundido, escala de 98,5% y leve oscurecimiento."
        ],
        "transition.motion.centuryTabBlurDrift": [
            .ptBR: "Aba com Deriva e Desfoque",
            .en: "Tab Drift with Blur",
            .es: "Pestaña con Deriva y Desenfoque"
        ],
        "transition.48.title": [
            .ptBR: "Aba com Deriva e Desfoque",
            .en: "Tab Drift with Blur",
            .es: "Pestaña con Deriva y Desenfoque"
        ],
        "transition.48.subtitle": [
            .ptBR: "A aba deriva 4,5% na direção do toque com desfoque de passagem.",
            .en: "The tab drifts 4.5% toward the tap direction with passing blur.",
            .es: "La pestaña deriva 4,5% en la dirección del toque con desenfoque de paso."
        ],
        "transition.motion.centurySegmentedWipeSwap": [
            .ptBR: "Segmentado com Varredura",
            .en: "Segmented Wipe Swap",
            .es: "Segmentado con Barrido"
        ],
        "transition.49.title": [
            .ptBR: "Segmentado com Varredura",
            .en: "Segmented Wipe Swap",
            .es: "Segmentado con Barrido"
        ],
        "transition.49.subtitle": [
            .ptBR: "O conteúdo do segmento varre por recorte na direção da escolha.",
            .en: "Segment content wipes by clip in the direction of the choice.",
            .es: "El contenido del segmento barre por recorte en la dirección de la elección."
        ],
        "transition.motion.centurySidebarSectionFade": [
            .ptBR: "Seção da Barra Lateral com Cor",
            .en: "Sidebar Section Color Fade",
            .es: "Sección de Barra Lateral con Color"
        ],
        "transition.50.title": [
            .ptBR: "Seção da Barra Lateral com Cor",
            .en: "Sidebar Section Color Fade",
            .es: "Sección de Barra Lateral con Color"
        ],
        "transition.50.subtitle": [
            .ptBR: "A seção nova entra dessaturada e ganha cor, sem mover nada.",
            .en: "The new section enters desaturated and gains color, moving nothing.",
            .es: "La sección nueva entra desaturada y gana color, sin mover nada."
        ],
        "transition.motion.centuryWorkspaceZoomOutSettle": [
            .ptBR: "Espaço de Trabalho que Recua",
            .en: "Workspace Zoom-Out Settle",
            .es: "Espacio de Trabajo que Retrocede"
        ],
        "transition.51.title": [
            .ptBR: "Espaço de Trabalho que Recua",
            .en: "Workspace Zoom-Out Settle",
            .es: "Espacio de Trabajo que Retrocede"
        ],
        "transition.51.subtitle": [
            .ptBR: "O espaço entra 4,5% maior e desfocado, recuando até assentar.",
            .en: "The workspace enters 4.5% larger and blurred, pulling back to settle.",
            .es: "El espacio entra 4,5% mayor y desenfocado, retrocediendo hasta asentarse."
        ],
        "transition.motion.centuryRowInsertSlideClip": [
            .ptBR: "Linha Inserida Deslizando",
            .en: "Row Inserting with Slide and Clip",
            .es: "Fila que se Inserta Deslizando"
        ],
        "transition.52.title": [
            .ptBR: "Linha Inserida Deslizando",
            .en: "Row Inserting with Slide and Clip",
            .es: "Fila que se Inserta Deslizando"
        ],
        "transition.52.subtitle": [
            .ptBR: "A linha abre altura por recorte enquanto desliza da esquerda.",
            .en: "The row opens its height by clip while sliding in from the leading side.",
            .es: "La fila abre su altura por recorte mientras se desliza desde la izquierda."
        ],
        "transition.motion.centuryRowDeleteCollapse": [
            .ptBR: "Linha Excluída Dessaturando",
            .en: "Row Deleted with Desaturation",
            .es: "Fila que se Elimina Desaturando"
        ],
        "transition.53.title": [
            .ptBR: "Linha Excluída Dessaturando",
            .en: "Row Deleted with Desaturation",
            .es: "Fila que se Elimina Desaturando"
        ],
        "transition.53.subtitle": [
            .ptBR: "Ao excluir, a linha perde a cor e encolhe antes de sumir.",
            .en: "On delete, the row loses color and shrinks before disappearing.",
            .es: "Al eliminar, la fila pierde el color y encoge antes de desaparecer."
        ],
        "transition.motion.centurySearchFieldExpand": [
            .ptBR: "Campo de Busca que Expande",
            .en: "Search Field Expanding",
            .es: "Campo de Búsqueda que se Expande"
        ],
        "transition.54.title": [
            .ptBR: "Campo de Busca que Expande",
            .en: "Search Field Expanding",
            .es: "Campo de Búsqueda que se Expande"
        ],
        "transition.54.subtitle": [
            .ptBR: "O campo cresce do ícone por recorte em pílula até a largura total.",
            .en: "The field grows from the icon by pill-shaped clip to full width.",
            .es: "El campo crece desde el icono por recorte en píldora hasta el ancho total."
        ],
        "transition.motion.centuryFilterChipsDrop": [
            .ptBR: "Chips de Filtro que Caem",
            .en: "Filter Chips Dropping In",
            .es: "Chips de Filtro que Caen"
        ],
        "transition.55.title": [
            .ptBR: "Chips de Filtro que Caem",
            .en: "Filter Chips Dropping In",
            .es: "Chips de Filtro que Caen"
        ],
        "transition.55.subtitle": [
            .ptBR: "Os chips caem do topo ancorados à esquerda com mola viva.",
            .en: "Chips drop from the top anchored to the leading edge with a lively spring.",
            .es: "Los chips caen desde arriba anclados a la izquierda con resorte vivo."
        ],
        "transition.motion.centuryGridItemBlurIn": [
            .ptBR: "Item de Grade com Desfoque",
            .en: "Grid Item Blurring In",
            .es: "Ítem de Cuadrícula con Desenfoque"
        ],
        "transition.56.title": [
            .ptBR: "Item de Grade com Desfoque",
            .en: "Grid Item Blurring In",
            .es: "Ítem de Cuadrícula con Desenfoque"
        ],
        "transition.56.subtitle": [
            .ptBR: "Itens da grade materializam a 92% com desfoque, prontos para cascata por índice.",
            .en: "Grid items materialize at 92% with blur, ready for per-index stagger.",
            .es: "Ítems de la cuadrícula se materializan al 92% con desenfoque, listos para cascada por índice."
        ],
        "transition.motion.centuryRefreshHeaderReveal": [
            .ptBR: "Cabeçalho Revelado ao Atualizar",
            .en: "Refresh Header Reveal",
            .es: "Encabezado Revelado al Actualizar"
        ],
        "transition.57.title": [
            .ptBR: "Cabeçalho Revelado ao Atualizar",
            .en: "Refresh Header Reveal",
            .es: "Encabezado Revelado al Actualizar"
        ],
        "transition.57.subtitle": [
            .ptBR: "O cabeçalho se revela por recorte enquanto o conteúdo desce dentro dele.",
            .en: "The header reveals by clip while content slides down inside it.",
            .es: "El encabezado se revela por recorte mientras el contenido baja dentro de él."
        ],
        "transition.motion.centuryNoResultsTiltIn": [
            .ptBR: "Sem Resultados com Inclinação",
            .en: "No Results Tilting In",
            .es: "Sin Resultados con Inclinación"
        ],
        "transition.58.title": [
            .ptBR: "Sem Resultados com Inclinação",
            .en: "No Results Tilting In",
            .es: "Sin Resultados con Inclinación"
        ],
        "transition.58.subtitle": [
            .ptBR: "O estado sem resultados entra inclinado -2 graus e assenta reto.",
            .en: "The no-results state enters tilted -2 degrees and settles straight.",
            .es: "El estado sin resultados entra inclinado -2 grados y se asienta recto."
        ],
        "transition.motion.centuryPhotoPagerCardSlide": [
            .ptBR: "Foto em Cartão Deslizante",
            .en: "Photo Pager Card Slide",
            .es: "Foto en Tarjeta Deslizante"
        ],
        "transition.59.title": [
            .ptBR: "Foto em Cartão Deslizante",
            .en: "Photo Pager Card Slide",
            .es: "Foto en Tarjeta Deslizante"
        ],
        "transition.59.subtitle": [
            .ptBR: "A foto viaja como cartão arredondado a 94%, a anterior escurece ao sair.",
            .en: "The photo travels as a rounded card at 94%, the previous dims as it leaves.",
            .es: "La foto viaja como tarjeta redondeada al 94%, la anterior oscurece al salir."
        ],
        "transition.motion.centuryPhotoZoomDismiss": [
            .ptBR: "Foto Dispensada Ampliando",
            .en: "Photo Dismissing by Zooming Out",
            .es: "Foto que se Descarta Ampliando"
        ],
        "transition.60.title": [
            .ptBR: "Foto Dispensada Ampliando",
            .en: "Photo Dismissing by Zooming Out",
            .es: "Foto que se Descarta Ampliando"
        ],
        "transition.60.subtitle": [
            .ptBR: "Ao fechar, a foto amplia 12%, desfoca e escurece até sumir.",
            .en: "On close, the photo zooms 12% larger, blurs and darkens away.",
            .es: "Al cerrar, la foto amplía 12%, se desenfoca y oscurece hasta desaparecer."
        ],
        "transition.motion.centuryVideoTheaterExpand": [
            .ptBR: "Vídeo que Abre o Letterbox",
            .en: "Video Theater Letterbox Expand",
            .es: "Video que Abre el Letterbox"
        ],
        "transition.61.title": [
            .ptBR: "Vídeo que Abre o Letterbox",
            .en: "Video Theater Letterbox Expand",
            .es: "Video que Abre el Letterbox"
        ],
        "transition.61.subtitle": [
            .ptBR: "As faixas pretas se abrem por recorte até o vídeo ocupar a tela.",
            .en: "The black bars open by clip until the video fills the screen.",
            .es: "Las franjas negras se abren por recorte hasta que el video llena la pantalla."
        ],
        "transition.motion.centuryGalleryIrisOpen": [
            .ptBR: "Íris de Galeria pela Diagonal",
            .en: "Gallery Iris by the Diagonal",
            .es: "Iris de Galería por la Diagonal"
        ],
        "transition.62.title": [
            .ptBR: "Íris de Galeria pela Diagonal",
            .en: "Gallery Iris by the Diagonal",
            .es: "Iris de Galería por la Diagonal"
        ],
        "transition.62.subtitle": [
            .ptBR: "Círculo abre a partir do ponto da foto cobrindo a diagonal inteira da tela.",
            .en: "A circle opens from the photo point covering the full screen diagonal.",
            .es: "Un círculo se abre desde el punto de la foto cubriendo la diagonal completa."
        ],
        "transition.motion.centuryStoryAdvanceWipe": [
            .ptBR: "Story que Avança por Varredura",
            .en: "Story Advancing by Wipe",
            .es: "Story que Avanza por Barrido"
        ],
        "transition.63.title": [
            .ptBR: "Story que Avança por Varredura",
            .en: "Story Advancing by Wipe",
            .es: "Story que Avanza por Barrido"
        ],
        "transition.63.subtitle": [
            .ptBR: "O próximo story varre da direita com leve zoom de 103%.",
            .en: "The next story wipes in from the trailing side with a slight 103% zoom.",
            .es: "El siguiente story barre desde la derecha con leve zoom de 103%."
        ],
        "transition.motion.centuryWaveformMaskReveal": [
            .ptBR: "Forma de Onda Revelada em Máscara",
            .en: "Waveform Revealed by Soft Mask",
            .es: "Forma de Onda Revelada en Máscara"
        ],
        "transition.64.title": [
            .ptBR: "Forma de Onda Revelada em Máscara",
            .en: "Waveform Revealed by Soft Mask",
            .es: "Forma de Onda Revelada en Máscara"
        ],
        "transition.64.subtitle": [
            .ptBR: "A forma de onda aparece da esquerda para a direita com borda suave e cor viva.",
            .en: "The waveform appears left to right with a soft edge and vivid color.",
            .es: "La forma de onda aparece de izquierda a derecha con borde suave y color vivo."
        ],
        "transition.motion.centuryLivePhotoSettle": [
            .ptBR: "Foto Viva que Assenta",
            .en: "Live Photo Settling",
            .es: "Foto Viva que se Asienta"
        ],
        "transition.65.title": [
            .ptBR: "Foto Viva que Assenta",
            .en: "Live Photo Settling",
            .es: "Foto Viva que se Asienta"
        ],
        "transition.65.subtitle": [
            .ptBR: "A foto entra ampliada, saturada e desfocada, assentando no quadro final.",
            .en: "The photo enters enlarged, saturated and blurred, settling into the final frame.",
            .es: "La foto entra ampliada, saturada y desenfocada, asentándose en el cuadro final."
        ],
        "transition.motion.centuryKeyboardAccessoryRise": [
            .ptBR: "Acessório do Teclado que Sobe",
            .en: "Keyboard Accessory Rising",
            .es: "Accesorio del Teclado que Sube"
        ],
        "transition.66.title": [
            .ptBR: "Acessório do Teclado que Sobe",
            .en: "Keyboard Accessory Rising",
            .es: "Accesorio del Teclado que Sube"
        ],
        "transition.66.subtitle": [
            .ptBR: "A barra de acessório sobe inteira com sombra para cima, colada ao teclado.",
            .en: "The accessory bar rises fully with upward shadow, glued to the keyboard.",
            .es: "La barra de accesorio sube completa con sombra hacia arriba, pegada al teclado."
        ],
        "transition.motion.centuryFieldErrorSpringShake": [
            .ptBR: "Erro de Campo com Mola Oscilante",
            .en: "Field Error on an Oscillating Spring",
            .es: "Error de Campo con Resorte Oscilante"
        ],
        "transition.67.title": [
            .ptBR: "Erro de Campo com Mola Oscilante",
            .en: "Field Error on an Oscillating Spring",
            .es: "Error de Campo con Resorte Oscilante"
        ],
        "transition.67.subtitle": [
            .ptBR: "A mensagem de erro entra deslocada e a mola subamortecida a faz oscilar até parar.",
            .en: "The error message enters offset and the underdamped spring makes it oscillate until it settles.",
            .es: "El mensaje de error entra desplazado y el resorte subamortiguado lo hace oscilar hasta parar."
        ],
        "transition.motion.centuryCodeSuccessMorph": [
            .ptBR: "Código Confirmado que Floresce",
            .en: "Verified Code Blooming",
            .es: "Código Confirmado que Florece"
        ],
        "transition.68.title": [
            .ptBR: "Código Confirmado que Floresce",
            .en: "Verified Code Blooming",
            .es: "Código Confirmado que Florece"
        ],
        "transition.68.subtitle": [
            .ptBR: "A confirmação cresce de 90% ganhando cor e brilho de sucesso.",
            .en: "The confirmation grows from 90% gaining color and success brightness.",
            .es: "La confirmación crece desde el 90% ganando color y brillo de éxito."
        ],
        "transition.motion.centuryPasswordRevealUnblur": [
            .ptBR: "Senha Revelada sem Desfoque",
            .en: "Password Revealed by Unblurring",
            .es: "Contraseña Revelada sin Desenfoque"
        ],
        "transition.69.title": [
            .ptBR: "Senha Revelada sem Desfoque",
            .en: "Password Revealed by Unblurring",
            .es: "Contraseña Revelada sin Desenfoque"
        ],
        "transition.69.subtitle": [
            .ptBR: "A senha aparece perdendo o desfoque de 14pt até ficar legível, sem fade.",
            .en: "The password appears, unblurring from 14pt until readable, with no fade.",
            .es: "La contraseña aparece perdiendo el desenfoque de 14pt hasta ser legible, sin fundido."
        ],
        "transition.motion.centuryBiometricGateOpen": [
            .ptBR: "Portão Biométrico que Abre",
            .en: "Biometric Gate Opening",
            .es: "Puerta Biométrica que se Abre"
        ],
        "transition.70.title": [
            .ptBR: "Portão Biométrico que Abre",
            .en: "Biometric Gate Opening",
            .es: "Puerta Biométrica que se Abre"
        ],
        "transition.70.subtitle": [
            .ptBR: "O conteúdo abre em círculo do centro ganhando cor, como destrancar.",
            .en: "Content opens in a circle from the center gaining color, like unlocking.",
            .es: "El contenido se abre en círculo desde el centro ganando color, como desbloquear."
        ],
        "transition.motion.centuryValidationSummaryExpand": [
            .ptBR: "Resumo de Validação que Expande",
            .en: "Validation Summary Expanding",
            .es: "Resumen de Validación que se Expande"
        ],
        "transition.71.title": [
            .ptBR: "Resumo de Validação que Expande",
            .en: "Validation Summary Expanding",
            .es: "Resumen de Validación que se Expande"
        ],
        "transition.71.subtitle": [
            .ptBR: "O resumo de erros abre altura por recorte descendo do topo do formulário.",
            .en: "The error summary opens its height by clip dropping from the form top.",
            .es: "El resumen de errores abre su altura por recorte bajando desde arriba del formulario."
        ],
        "transition.motion.centuryWizardStepWipe": [
            .ptBR: "Etapa do Assistente com Varredura",
            .en: "Wizard Step Wipe",
            .es: "Etapa del Asistente con Barrido"
        ],
        "transition.72.title": [
            .ptBR: "Etapa do Assistente com Varredura",
            .en: "Wizard Step Wipe",
            .es: "Etapa del Asistente con Barrido"
        ],
        "transition.72.subtitle": [
            .ptBR: "A etapa nova varre parcialmente enquanto desliza 16% na direção do fluxo.",
            .en: "The new step partially wipes while sliding 16% along the flow direction.",
            .es: "La etapa nueva barre parcialmente mientras se desliza un 16% en la dirección del flujo."
        ],
        "transition.motion.centuryOnboardingWaveReveal": [
            .ptBR: "Onboarding Revelado em Onda",
            .en: "Onboarding Wave Reveal",
            .es: "Onboarding Revelado en Onda"
        ],
        "transition.73.title": [
            .ptBR: "Onboarding Revelado em Onda",
            .en: "Onboarding Wave Reveal",
            .es: "Onboarding Revelado en Onda"
        ],
        "transition.73.subtitle": [
            .ptBR: "A página sobe com borda em onda senoidal de verdade, recortada.",
            .en: "The page rises with a true sine-wave edge, clipped.",
            .es: "La página sube con borde en onda senoidal real, recortada."
        ],
        "transition.motion.centuryOnboardingCardFan": [
            .ptBR: "Cartão de Onboarding em Leque",
            .en: "Onboarding Card Fan",
            .es: "Tarjeta de Onboarding en Abanico"
        ],
        "transition.74.title": [
            .ptBR: "Cartão de Onboarding em Leque",
            .en: "Onboarding Card Fan",
            .es: "Tarjeta de Onboarding en Abanico"
        ],
        "transition.74.subtitle": [
            .ptBR: "O cartão entra girando 6 graus a partir da base, como carta em leque.",
            .en: "The card enters rotating 6 degrees from the bottom, like a fanned card.",
            .es: "La tarjeta entra girando 6 grados desde la base, como carta en abanico."
        ],
        "transition.motion.centuryPaywallPriceSwap": [
            .ptBR: "Preço do Paywall que Troca",
            .en: "Paywall Price Swap",
            .es: "Precio del Paywall que Cambia"
        ],
        "transition.75.title": [
            .ptBR: "Preço do Paywall que Troca",
            .en: "Paywall Price Swap",
            .es: "Precio del Paywall que Cambia"
        ],
        "transition.75.subtitle": [
            .ptBR: "O preço novo materializa com desfoque e escala curta ao trocar o plano.",
            .en: "The new price materializes with blur and short scale when switching plans.",
            .es: "El precio nuevo se materializa con desenfoque y escala corta al cambiar el plan."
        ],
        "transition.motion.centuryTrialBannerUnfold": [
            .ptBR: "Banner de Teste que Desdobra",
            .en: "Trial Banner Unfolding",
            .es: "Banner de Prueba que se Despliega"
        ],
        "transition.76.title": [
            .ptBR: "Banner de Teste que Desdobra",
            .en: "Trial Banner Unfolding",
            .es: "Banner de Prueba que se Despliega"
        ],
        "transition.76.subtitle": [
            .ptBR: "O banner desdobra na vertical a partir do topo até a altura cheia.",
            .en: "The banner unfolds vertically from the top to full height.",
            .es: "El banner se despliega en vertical desde arriba hasta la altura completa."
        ],
        "transition.motion.centuryFeatureTourSpotlight": [
            .ptBR: "Tour com Holofote Radial",
            .en: "Feature Tour Spotlight",
            .es: "Tour con Foco Radial"
        ],
        "transition.77.title": [
            .ptBR: "Tour com Holofote Radial",
            .en: "Feature Tour Spotlight",
            .es: "Tour con Foco Radial"
        ],
        "transition.77.subtitle": [
            .ptBR: "Um holofote radial abre do centro revelando o recurso em destaque.",
            .en: "A radial spotlight opens from the center revealing the featured capability.",
            .es: "Un foco radial se abre desde el centro revelando la función destacada."
        ],
        "transition.motion.centuryWelcomeHeroBloom": [
            .ptBR: "Herói de Boas-Vindas que Floresce",
            .en: "Welcome Hero Blooming",
            .es: "Héroe de Bienvenida que Florece"
        ],
        "transition.78.title": [
            .ptBR: "Herói de Boas-Vindas que Floresce",
            .en: "Welcome Hero Blooming",
            .es: "Héroe de Bienvenida que Florece"
        ],
        "transition.78.subtitle": [
            .ptBR: "O cartão herói floresce de 88% com raio grande e sombra profunda.",
            .en: "The hero card blooms from 88% with a large radius and deep shadow.",
            .es: "La tarjeta héroe florece desde el 88% con radio grande y sombra profunda."
        ],
        "transition.motion.centurySuccessToastPop": [
            .ptBR: "Toast de Sucesso que Estoura",
            .en: "Success Toast Popping",
            .es: "Toast de Éxito que Estalla"
        ],
        "transition.79.title": [
            .ptBR: "Toast de Sucesso que Estoura",
            .en: "Success Toast Popping",
            .es: "Toast de Éxito que Estalla"
        ],
        "transition.79.subtitle": [
            .ptBR: "O toast estoura de 78% ancorado na base com mola bem viva.",
            .en: "The toast pops from 78% anchored at the bottom on a lively spring.",
            .es: "El toast estalla desde el 78% anclado en la base con resorte bien vivo."
        ],
        "transition.motion.centuryErrorBannerTiltDrop": [
            .ptBR: "Banner de Erro Inclinado",
            .en: "Error Banner Tilted Drop",
            .es: "Banner de Error Inclinado"
        ],
        "transition.80.title": [
            .ptBR: "Banner de Erro Inclinado",
            .en: "Error Banner Tilted Drop",
            .es: "Banner de Error Inclinado"
        ],
        "transition.80.subtitle": [
            .ptBR: "O banner de erro desce a própria altura inclinado -1,2 grau e endireita.",
            .en: "The error banner drops its own height tilted -1.2 degrees and straightens.",
            .es: "El banner de error baja su propia altura inclinado -1,2 grados y se endereza."
        ],
        "transition.motion.centuryUndoBarRise": [
            .ptBR: "Barra de Desfazer que Sobe",
            .en: "Undo Bar Rising",
            .es: "Barra de Deshacer que Sube"
        ],
        "transition.81.title": [
            .ptBR: "Barra de Desfazer que Sobe",
            .en: "Undo Bar Rising",
            .es: "Barra de Deshacer que Sube"
        ],
        "transition.81.subtitle": [
            .ptBR: "A barra de desfazer sobe 65% da altura como cartão com sombra.",
            .en: "The undo bar rises 65% of its height as a shadowed card.",
            .es: "La barra de deshacer sube 65% de su altura como tarjeta con sombra."
        ],
        "transition.motion.centuryOfflineBarCompress": [
            .ptBR: "Barra Offline Dessaturada",
            .en: "Offline Bar Desaturated",
            .es: "Barra Sin Conexión Desaturada"
        ],
        "transition.82.title": [
            .ptBR: "Barra Offline Dessaturada",
            .en: "Offline Bar Desaturated",
            .es: "Barra Sin Conexión Desaturada"
        ],
        "transition.82.subtitle": [
            .ptBR: "O estado offline entra sem cor, escurecido e com contraste reduzido.",
            .en: "The offline state enters colorless, darkened and with reduced contrast.",
            .es: "El estado sin conexión entra sin color, oscurecido y con contraste reducido."
        ],
        "transition.motion.centuryStatusPillExpand": [
            .ptBR: "Pílula de Status que Expande",
            .en: "Status Pill Expanding",
            .es: "Píldora de Estado que se Expande"
        ],
        "transition.83.title": [
            .ptBR: "Pílula de Status que Expande",
            .en: "Status Pill Expanding",
            .es: "Píldora de Estado que se Expande"
        ],
        "transition.83.subtitle": [
            .ptBR: "A pílula cresce do centro por recorte arredondado até a largura do texto.",
            .en: "The pill grows from the center by rounded clip to the text width.",
            .es: "La píldora crece desde el centro por recorte redondeado hasta el ancho del texto."
        ],
        "transition.motion.centuryNotificationStackExpand": [
            .ptBR: "Pilha de Notificações que Expande",
            .en: "Notification Stack Expanding",
            .es: "Pila de Notificaciones que se Expande"
        ],
        "transition.84.title": [
            .ptBR: "Pilha de Notificações que Expande",
            .en: "Notification Stack Expanding",
            .es: "Pila de Notificaciones que se Expande"
        ],
        "transition.84.subtitle": [
            .ptBR: "A pilha expande do topo ganhando sombra e perdendo raio ao abrir.",
            .en: "The stack expands from the top gaining shadow and shedding radius as it opens.",
            .es: "La pila se expande desde arriba ganando sombra y perdiendo radio al abrirse."
        ],
        "transition.motion.centuryBadgeCountPop": [
            .ptBR: "Contador que Estoura no Canto",
            .en: "Badge Count Popping in Corner",
            .es: "Contador que Estalla en la Esquina"
        ],
        "transition.85.title": [
            .ptBR: "Contador que Estoura no Canto",
            .en: "Badge Count Popping in Corner",
            .es: "Contador que Estalla en la Esquina"
        ],
        "transition.85.subtitle": [
            .ptBR: "O contador estoura de 45% ancorado no canto superior direito do ícone.",
            .en: "The count pops from 45% anchored at the icon's top-trailing corner.",
            .es: "El contador estalla desde el 45% anclado en la esquina superior derecha del icono."
        ],
        "transition.motion.centuryCardFlipHalfTurn": [
            .ptBR: "Cartão que Vira Meia Volta",
            .en: "Card Half-Turn Flip",
            .es: "Tarjeta que Gira Media Vuelta"
        ],
        "transition.86.title": [
            .ptBR: "Cartão que Vira Meia Volta",
            .en: "Card Half-Turn Flip",
            .es: "Tarjeta que Gira Media Vuelta"
        ],
        "transition.86.subtitle": [
            .ptBR: "O verso do cartão entra girando 72 graus no eixo Y até ficar plano.",
            .en: "The card back enters rotating 72 degrees on the Y axis until flat.",
            .es: "El reverso de la tarjeta entra girando 72 grados en el eje Y hasta quedar plano."
        ],
        "transition.motion.centuryCardPeekExpand": [
            .ptBR: "Cartão que Espia e Expande",
            .en: "Peeking Card Expanding",
            .es: "Tarjeta Asomada que se Expande"
        ],
        "transition.87.title": [
            .ptBR: "Cartão que Espia e Expande",
            .en: "Peeking Card Expanding",
            .es: "Tarjeta Asomada que se Expande"
        ],
        "transition.87.subtitle": [
            .ptBR: "O cartão que espia na base sobe e cresce assentando como folha curta.",
            .en: "The card peeking at the bottom rises and grows settling as a short sheet.",
            .es: "La tarjeta asomada en la base sube y crece asentándose como hoja corta."
        ],
        "transition.motion.centuryAccordionCenterOpen": [
            .ptBR: "Acordeão que Abre do Centro",
            .en: "Accordion Opening from Center",
            .es: "Acordeón que se Abre desde el Centro"
        ],
        "transition.88.title": [
            .ptBR: "Acordeão que Abre do Centro",
            .en: "Accordion Opening from Center",
            .es: "Acordeón que se Abre desde el Centro"
        ],
        "transition.88.subtitle": [
            .ptBR: "A seção abre do centro por recorte com o conteúdo em parallax interno.",
            .en: "The section opens from the center by clip with content in inner parallax.",
            .es: "La sección se abre desde el centro por recorte con contenido en parallax interno."
        ],
        "transition.motion.centuryMapPinToCard": [
            .ptBR: "Pino do Mapa que Vira Cartão",
            .en: "Map Pin Growing into Card",
            .es: "Pin del Mapa que se Vuelve Tarjeta"
        ],
        "transition.89.title": [
            .ptBR: "Pino do Mapa que Vira Cartão",
            .en: "Map Pin Growing into Card",
            .es: "Pin del Mapa que se Vuelve Tarjeta"
        ],
        "transition.89.subtitle": [
            .ptBR: "O cartão cresce de 34% ancorado na base, onde o pino estava.",
            .en: "The card grows from 34% anchored at the bottom, where the pin was.",
            .es: "La tarjeta crece desde el 34% anclada en la base, donde estaba el pin."
        ],
        "transition.motion.centuryTicketDiagonalReveal": [
            .ptBR: "Bilhete Revelado na Diagonal",
            .en: "Ticket Diagonal Reveal",
            .es: "Billete Revelado en Diagonal"
        ],
        "transition.90.title": [
            .ptBR: "Bilhete Revelado na Diagonal",
            .en: "Ticket Diagonal Reveal",
            .es: "Billete Revelado en Diagonal"
        ],
        "transition.90.subtitle": [
            .ptBR: "O bilhete se revela por varredura diagonal inclinando 1 grau.",
            .en: "The ticket reveals by diagonal wipe tilting 1 degree.",
            .es: "El billete se revela por barrido diagonal inclinando 1 grado."
        ],
        "transition.motion.centuryProfileHeaderCollapse": [
            .ptBR: "Cabeçalho de Perfil que Colapsa",
            .en: "Profile Header Collapsing",
            .es: "Encabezado de Perfil que Colapsa"
        ],
        "transition.91.title": [
            .ptBR: "Cabeçalho de Perfil que Colapsa",
            .en: "Profile Header Collapsing",
            .es: "Encabezado de Perfil que Colapsa"
        ],
        "transition.91.subtitle": [
            .ptBR: "O cabeçalho entra comprimido a 68% da altura ancorado no topo.",
            .en: "The header enters compressed to 68% height anchored at the top.",
            .es: "El encabezado entra comprimido al 68% de altura anclado arriba."
        ],
        "transition.motion.centuryHeroParallaxExit": [
            .ptBR: "Herói que Sai em Parallax",
            .en: "Hero Exiting in Parallax",
            .es: "Héroe que Sale en Parallax"
        ],
        "transition.92.title": [
            .ptBR: "Herói que Sai em Parallax",
            .en: "Hero Exiting in Parallax",
            .es: "Héroe que Sale en Parallax"
        ],
        "transition.92.subtitle": [
            .ptBR: "Ao sair, o herói amplia 9%, escurece e desfoca levemente.",
            .en: "On exit, the hero zooms 9% larger, darkens and slightly blurs.",
            .es: "Al salir, el héroe amplía 9%, oscurece y se desenfoca levemente."
        ],
        "transition.motion.centurySkeletonResolve": [
            .ptBR: "Esqueleto que se Resolve",
            .en: "Skeleton Resolving into Content",
            .es: "Esqueleto que se Resuelve"
        ],
        "transition.93.title": [
            .ptBR: "Esqueleto que se Resolve",
            .en: "Skeleton Resolving into Content",
            .es: "Esqueleto que se Resuelve"
        ],
        "transition.93.subtitle": [
            .ptBR: "O conteúdo nasce desfocado e dessaturado como esqueleto e se resolve nítido.",
            .en: "Content is born blurred and desaturated like a skeleton and resolves sharp.",
            .es: "El contenido nace desenfocado y desaturado como esqueleto y se resuelve nítido."
        ],
        "transition.motion.centuryLoadingToSuccessTurn": [
            .ptBR: "Carregando que Vira Sucesso",
            .en: "Loading Turning into Success",
            .es: "Cargando que se Vuelve Éxito"
        ],
        "transition.94.title": [
            .ptBR: "Carregando que Vira Sucesso",
            .en: "Loading Turning into Success",
            .es: "Cargando que se Vuelve Éxito"
        ],
        "transition.94.subtitle": [
            .ptBR: "O sucesso entra girando -32 graus a 68% e assenta reto e colorido.",
            .en: "Success enters rotating -32 degrees at 68% and settles straight and colored.",
            .es: "El éxito entra girando -32 grados al 68% y se asienta recto y colorido."
        ],
        "transition.motion.centuryEmptyStateDropIn": [
            .ptBR: "Estado Vazio que Pousa",
            .en: "Empty State Landing",
            .es: "Estado Vacío que Aterriza"
        ],
        "transition.95.title": [
            .ptBR: "Estado Vazio que Pousa",
            .en: "Empty State Landing",
            .es: "Estado Vacío que Aterriza"
        ],
        "transition.95.subtitle": [
            .ptBR: "A ilustração do vazio pousa inclinada -3 graus com mola macia.",
            .en: "The empty illustration lands tilted -3 degrees on a soft spring.",
            .es: "La ilustración del vacío aterriza inclinada -3 grados con resorte suave."
        ],
        "transition.motion.centuryThemeDiagonalSweep": [
            .ptBR: "Tema que Varre na Diagonal",
            .en: "Theme Diagonal Sweep",
            .es: "Tema que Barre en Diagonal"
        ],
        "transition.96.title": [
            .ptBR: "Tema que Varre na Diagonal",
            .en: "Theme Diagonal Sweep",
            .es: "Tema que Barre en Diagonal"
        ],
        "transition.96.subtitle": [
            .ptBR: "O tema novo varre a tela na diagonal revelando a aparência trocada.",
            .en: "The new theme sweeps diagonally revealing the switched appearance.",
            .es: "El tema nuevo barre en diagonal revelando la apariencia cambiada."
        ],
        "transition.motion.centuryAccentHueMorph": [
            .ptBR: "Cor de Destaque que se Transforma",
            .en: "Accent Color Morphing",
            .es: "Color de Acento que se Transforma"
        ],
        "transition.97.title": [
            .ptBR: "Cor de Destaque que se Transforma",
            .en: "Accent Color Morphing",
            .es: "Color de Acento que se Transforma"
        ],
        "transition.97.subtitle": [
            .ptBR: "A cor entra girada 42 graus no círculo cromático e assenta no novo destaque.",
            .en: "Color enters rotated 42 degrees on the color wheel and settles on the new accent.",
            .es: "El color entra girado 42 grados en el círculo cromático y se asienta en el nuevo acento."
        ],
        "transition.motion.centuryReconnectColorReturn": [
            .ptBR: "Reconectado com Cor de Volta",
            .en: "Reconnected with Color Returning",
            .es: "Reconectado con Color de Vuelta"
        ],
        "transition.98.title": [
            .ptBR: "Reconectado com Cor de Volta",
            .en: "Reconnected with Color Returning",
            .es: "Reconectado con Color de Vuelta"
        ],
        "transition.98.subtitle": [
            .ptBR: "Ao reconectar, a cor volta por inteiro e o brilho se normaliza.",
            .en: "On reconnect, color returns in full and brightness normalizes.",
            .es: "Al reconectar, el color vuelve por completo y el brillo se normaliza."
        ],
        "transition.motion.centuryCalmFadeSettle": [
            .ptBR: "Fade Tranquilo de Acessibilidade",
            .en: "Calm Accessibility Fade",
            .es: "Fundido Tranquilo de Accesibilidad"
        ],
        "transition.99.title": [
            .ptBR: "Fade Tranquilo de Acessibilidade",
            .en: "Calm Accessibility Fade",
            .es: "Fundido Tranquilo de Accesibilidad"
        ],
        "transition.99.subtitle": [
            .ptBR: "Só fade e escala de 99,2%: o preset pensado para movimento reduzido.",
            .en: "Fade and 99.2% scale only: the preset designed for reduced motion.",
            .es: "Solo fundido y escala de 99,2%: el preset pensado para movimiento reducido."
        ],
        "transition.motion.centuryLaunchRevealSettle": [
            .ptBR: "Abertura do App que Assenta",
            .en: "App Launch Reveal Settling",
            .es: "Apertura de la App que se Asienta"
        ],
        "transition.100.title": [
            .ptBR: "Abertura do App que Assenta",
            .en: "App Launch Reveal Settling",
            .es: "Apertura de la App que se Asienta"
        ],
        "transition.100.subtitle": [
            .ptBR: "A tela inicial nasce 15% maior, brilhante e desfocada, assentando a partir da splash.",
            .en: "The home screen starts 15% larger, bright and blurred, settling in from the splash.",
            .es: "La pantalla inicial nace un 15% más grande, brillante y desenfocada, asentándose desde la splash."
        ],
        "transition.motion.tokenMatchMorph": [
            .ptBR: "Tokens que Voam para o Novo Lugar",
            .en: "Matching Tokens Flying to Their New Places",
            .es: "Tokens que Vuelan a su Nuevo Lugar"
        ],
        "transition.101.title": [
            .ptBR: "Tokens que Voam para o Novo Lugar",
            .en: "Matching Tokens Flying to Their New Places",
            .es: "Tokens que Vuelan a su Nuevo Lugar"
        ],
        "transition.101.subtitle": [
            .ptBR: "O que permanece voa para a nova posição; só o novo entra e o que sai se dissolve.",
            .en: "What stays flies to its new place; only the new enters and what leaves dissolves.",
            .es: "Lo que permanece vuela a su nueva posición; solo entra lo nuevo y lo que sale se disuelve."
        ],
        "transition.101.legend.matched": [
            .ptBR: "permanece",
            .en: "stays",
            .es: "permanece"
        ],
        "transition.101.legend.entering": [
            .ptBR: "novo",
            .en: "new",
            .es: "nuevo"
        ],
        "transition.101.legend.leaving": [
            .ptBR: "sai",
            .en: "leaves",
            .es: "sale"
        ],
        "transition.motion.gridStaggerFromCenter": [
            .ptBR: "Grade que Nasce do Centro em Cascata",
            .en: "Grid Staggering Out From the Center",
            .es: "Cuadrícula que Nace del Centro en Cascada"
        ],
        "transition.102.title": [
            .ptBR: "Grade que Nasce do Centro em Cascata",
            .en: "Grid Staggering Out From the Center",
            .es: "Cuadrícula que Nace del Centro en Cascada"
        ],
        "transition.102.subtitle": [
            .ptBR: "Cada item espera conforme a distância do centro: a grade floresce de dentro para fora.",
            .en: "Each tile waits by its distance from the center: the grid blooms from the inside out.",
            .es: "Cada ítem espera según su distancia del centro: la cuadrícula florece de adentro hacia afuera."
        ],
        "transition.motion.scrambleTextReveal": [
            .ptBR: "Título que Decodifica Letra a Letra",
            .en: "Headline Decoding Letter by Letter",
            .es: "Título que se Decodifica Letra a Letra"
        ],
        "transition.103.title": [
            .ptBR: "Título que Decodifica Letra a Letra",
            .en: "Headline Decoding Letter by Letter",
            .es: "Título que se Decodifica Letra a Letra"
        ],
        "transition.103.subtitle": [
            .ptBR: "Os caracteres embaralham e assentam da esquerda para a direita, como um sinal sintonizando.",
            .en: "Characters scramble and settle left to right, like a signal tuning in.",
            .es: "Los caracteres se mezclan y se asientan de izquierda a derecha, como una señal sintonizando."
        ],
        "transition.motion.motionPathFlight": [
            .ptBR: "Cartão Voando por uma Curva até o Topo",
            .en: "Card Flying Along a Curved Path",
            .es: "Tarjeta Volando por una Curva hasta Arriba"
        ],
        "transition.104.title": [
            .ptBR: "Cartão Voando por uma Curva até o Topo",
            .en: "Card Flying Along a Curved Path",
            .es: "Tarjeta Volando por una Curva hasta Arriba"
        ],
        "transition.104.subtitle": [
            .ptBR: "A miniatura sai da lista, voa numa curva de Bézier e pousa como destaque, crescendo no caminho.",
            .en: "The thumbnail leaves the list, flies a Bezier curve, and lands as the hero, growing along the way.",
            .es: "La miniatura sale de la lista, vuela en una curva de Bézier y aterriza como destacado, creciendo en el camino."
        ],
        "transition.motion.originStaggerMenu": [
            .ptBR: "Itens do Menu Nascendo do Botão",
            .en: "Menu Rows Emanating From Their Button",
            .es: "Ítems del Menú Naciendo del Botón"
        ],
        "transition.105.title": [
            .ptBR: "Itens do Menu Nascendo do Botão",
            .en: "Menu Rows Emanating From Their Button",
            .es: "Ítems del Menú Naciendo del Botón"
        ],
        "transition.105.subtitle": [
            .ptBR: "Cada item nasce do botão que o chamou, com atraso pela distância até a origem.",
            .en: "Each row is born from the button that called it, delayed by its distance from the origin.",
            .es: "Cada ítem nace del botón que lo llamó, con retraso según su distancia al origen."
        ],
        "micro.code_title": [
            .ptBR: "Código SwiftUI — Microinteração",
            .en: "SwiftUI Code — Micro-Interaction",
            .es: "Código SwiftUI — Microinteracción"
        ],
        "micro.code_subtitle": [
            .ptBR: "Referência %@ • Pronta para copiar",
            .en: "Reference %@ • Ready to copy",
            .es: "Referencia %@ • Lista para copiar"
        ],
        "micro.copy_code": [
            .ptBR: "Copiar Código SwiftUI",
            .en: "Copy SwiftUI Code",
            .es: "Copiar Código SwiftUI"
        ],
        "micro.toast_copied": [
            .ptBR: "Código SwiftUI da microinteração copiado",
            .en: "SwiftUI micro-interaction code copied",
            .es: "Código SwiftUI de la microinteracción copiado"
        ],
        "micro.theme.dark": [
            .ptBR: "Escuro",
            .en: "Dark",
            .es: "Oscuro"
        ],
        "micro.theme.light": [
            .ptBR: "Claro",
            .en: "Light",
            .es: "Claro"
        ],
        "micro.tap_hint": [
            .ptBR: "Toque na tela ou use Repetir efeito",
            .en: "Tap the screen or use Replay effect",
            .es: "Toca la pantalla o usa Repetir efecto"
        ],
        "micro.reset_state": [
            .ptBR: "Restaurar Estado",
            .en: "Reset State",
            .es: "Restablecer Estado"
        ],
        "micro.replay": [
            .ptBR: "Repetir efeito",
            .en: "Replay effect",
            .es: "Repetir efecto"
        ],
        "micro.trigger": [
            .ptBR: "Disparar microinteração",
            .en: "Trigger Micro-Interaction",
            .es: "Disparar Microinteracción"
        ],
        "micro.catalog_title": [
            .ptBR: "Biblioteca de microinterações e Liquid Glass (%d)",
            .en: "Micro-Interactions & Liquid Glass Library (%d)",
            .es: "Biblioteca de Microinteracciones y Liquid Glass (%d)"
        ],
        "micro.catalog_subtitle": [
            .ptBR: "Componentes comerciais e de código aberto com Metal, SceneKit 3D e SpriteKit",
            .en: "Commercial and open-source components with Metal, SceneKit 3D and SpriteKit",
            .es: "Componentes comerciales y de código abierto con Metal, SceneKit 3D y SpriteKit"
        ],
        "micro.search": [
            .ptBR: "Buscar ou filtrar...",
            .en: "Search or filter...",
            .es: "Buscar o filtrar..."
        ],
        "micro.all_engines": [
            .ptBR: "Todos os Motores",
            .en: "All Engines",
            .es: "Todos los Motores"
        ],
        "micro.all_categories": [
            .ptBR: "Todas (%d)",
            .en: "All (%d)",
            .es: "Todas (%d)"
        ],
        "micro.filter.symbols": [
            .ptBR: "Símbolos (%d)",
            .en: "Symbols (%d)",
            .es: "Símbolos (%d)"
        ],
        "micro.metal.liquid_pill": [
            .ptBR: "Refração Metal",
            .en: "Metal Refraction",
            .es: "Refracción Metal"
        ],
        "micro.metal.liquid_gpu": [
            .ptBR: "Liquid Glass GPU",
            .en: "Liquid Glass GPU",
            .es: "Liquid Glass GPU"
        ],
        "micro.metal.fbm_border": [
            .ptBR: "Shader FBM + borda especular",
            .en: "FBM shader + specular rim",
            .es: "Shader FBM + borde especular"
        ],
        "micro.pass.unlocked": [
            .ptBR: "ACESSO DESBLOQUEADO",
            .en: "ACCESS UNLOCKED",
            .es: "ACCESO DESBLOQUEADO"
        ],
        "micro.pass.tap_tilt": [
            .ptBR: "TOQUE PARA INCLINAR",
            .en: "TAP TO TILT",
            .es: "TOCA PARA INCLINAR"
        ],
        "micro.cta.gpu_rendered": [
            .ptBR: "Renderizado na GPU",
            .en: "GPU Rendered",
            .es: "Renderizado en GPU"
        ],
        "micro.cta.continue_glass": [
            .ptBR: "Continuar com Liquid Glass",
            .en: "Continue with Liquid Glass",
            .es: "Continuar con Liquid Glass"
        ],
        "micro.sheet.title": [
            .ptBR: "Painel Liquid Glass",
            .en: "Liquid Glass Sheet",
            .es: "Panel Liquid Glass"
        ],
        "micro.sheet.expanded": [
            .ptBR: "Detent Expandido • Desfoque Multicamada",
            .en: "Expanded Detent • Multi-Layer Blur",
            .es: "Detent Expandido • Desenfoque Multicapa"
        ],
        "micro.sheet.tap_expand": [
            .ptBR: "Toque para expandir a gaveta",
            .en: "Tap to expand drawer",
            .es: "Toca para expandir el panel"
        ],
        "micro.sheet.brightness": [
            .ptBR: "Brilho",
            .en: "Brightness",
            .es: "Brillo"
        ],
        "micro.sheet.refraction": [
            .ptBR: "Refração",
            .en: "Refraction",
            .es: "Refracción"
        ],
        "micro.sheet.shadow": [
            .ptBR: "Sombra",
            .en: "Shadow",
            .es: "Sombra"
        ],
        "micro.island.focus_active": [
            .ptBR: "Sessão de Foco Ativa",
            .en: "Focus Session Active",
            .es: "Sesión de Concentración Activa"
        ],
        "micro.island.paused": [
            .ptBR: "Temporizador em Pausa",
            .en: "Timer Paused",
            .es: "Temporizador en Pausa"
        ],
        "micro.island.remaining": [
            .ptBR: "24:59 restantes • Modo Não Perturbe",
            .en: "24:59 remaining • Do Not Disturb",
            .es: "24:59 restantes • Modo No Molestar"
        ],
        "micro.ride.arriving": [
            .ptBR: "Chegando em 2 min",
            .en: "Arriving in 2 min",
            .es: "Llegando en 2 min"
        ],
        "micro.ride.on_way": [
            .ptBR: "Motorista a caminho",
            .en: "Driver on the way",
            .es: "Conductor en camino"
        ],
        "micro.ride.message": [
            .ptBR: "Mensagem",
            .en: "Message",
            .es: "Mensaje"
        ],
        "micro.ride.share": [
            .ptBR: "Compartilhar",
            .en: "Share",
            .es: "Compartir"
        ],
        "micro.pay.approved": [
            .ptBR: "Pagamento Aprovado",
            .en: "Payment Approved",
            .es: "Pago Aprobado"
        ],
        "micro.pay.hold_to_pay": [
            .ptBR: "Aproxime para Pagar",
            .en: "Hold Near to Pay",
            .es: "Acerca para Pagar"
        ],
        "micro.slide.confirmed": [
            .ptBR: "Confirmado!",
            .en: "Confirmed!",
            .es: "¡Confirmado!"
        ],
        "micro.slide.prompt": [
            .ptBR: "Deslize para confirmar",
            .en: "Slide to confirm",
            .es: "Desliza para confirmar"
        ],
        "micro.pin.unlocked": [
            .ptBR: "Desbloqueado",
            .en: "Unlocked",
            .es: "Desbloqueado"
        ],
        "micro.pin.enter": [
            .ptBR: "Digite o PIN",
            .en: "Enter PIN",
            .es: "Ingresa el PIN"
        ],
        "micro.get.installed": [
            .ptBR: "Instalado",
            .en: "Installed",
            .es: "Instalado"
        ],
        "micro.get.action": [
            .ptBR: "Obter App",
            .en: "Get App",
            .es: "Obtener App"
        ],
        "micro.route.header": [
            .ptBR: "CORRIDA MATINAL",
            .en: "MORNING RUN",
            .es: "CARRERA MATUTINA"
        ],
        "micro.route.time": [
            .ptBR: "TEMPO",
            .en: "TIME",
            .es: "TIEMPO"
        ],
        "micro.route.elevation": [
            .ptBR: "ELEVAÇÃO",
            .en: "ELEVATION",
            .es: "ELEVACIÓN"
        ],
        "micro.stay.guest_favorite": [
            .ptBR: "Preferido dos Hóspedes",
            .en: "Guest Favorite",
            .es: "Favorito de los Huéspedes"
        ],
        "micro.stay.listing": [
            .ptBR: "Loft Panorâmico • Ilhabela",
            .en: "Panoramic Loft • Ilhabela",
            .es: "Loft Panorámico • Ilhabela"
        ],
        "micro.stay.night": [
            .ptBR: "R$ 680 / noite",
            .en: "$135 / night",
            .es: "$135 / noche"
        ],
        "micro.stay.pin": [
            .ptBR: "R$ 680",
            .en: "$135",
            .es: "$135"
        ],
        "micro.pass.gate": [
            .ptBR: "PORTÃO",
            .en: "GATE",
            .es: "PUERTA"
        ],
        "micro.pass.seat": [
            .ptBR: "ASSENTO",
            .en: "SEAT",
            .es: "ASIENTO"
        ],
        "micro.pass.status": [
            .ptBR: "STATUS",
            .en: "STATUS",
            .es: "ESTADO"
        ],
        "micro.pass.boarding": [
            .ptBR: "EMBARQUE",
            .en: "BOARDING",
            .es: "EMBARQUE"
        ],
        "micro.pass.on_time": [
            .ptBR: "NO HORÁRIO",
            .en: "ON TIME",
            .es: "A TIEMPO"
        ],
        "micro.hero.expanded": [
            .ptBR: "Detalhe Hero Expandido",
            .en: "Expanded Hero Detail",
            .es: "Detalle Hero Expandido"
        ],
        "micro.hero.thumb": [
            .ptBR: "Miniatura Hero",
            .en: "Hero Thumbnail",
            .es: "Miniatura Hero"
        ],
        "mode.palette": [
            .ptBR: "Paleta",
            .en: "Palette",
            .es: "Paleta"
        ],
        "mode.palette.subtitle": [
            .ptBR: "Tokens claro/escuro em OKLCH",
            .en: "Light/Dark tokens in OKLCH",
            .es: "Tokens claro/oscuro en OKLCH"
        ],
        "mode.map_kit": [
            .ptBR: "MapKit 3D",
            .en: "MapKit 3D",
            .es: "MapKit 3D"
        ],
        "mode.map_kit.subtitle": [
            .ptBR: "Câmera, elevação e estilos de mapa",
            .en: "Camera, elevation and map styles",
            .es: "Cámara, elevación y estilos de mapa"
        ],
        "mode.animations": [
            .ptBR: "Animações",
            .en: "Animations",
            .es: "Animaciones"
        ],
        "mode.animations.subtitle": [
            .ptBR: "Catálogo em tela cheia",
            .en: "Full-screen catalog",
            .es: "Catálogo a pantalla completa"
        ],
        "mode.transitions.subtitle": [
            .ptBR: "Nativas, 3D, geométricas e físicas",
            .en: "Native, 3D, geometric and physics",
            .es: "Nativas, 3D, geométricas y físicas"
        ],
        "mode.micro": [
            .ptBR: "Microinterações",
            .en: "Micro-Interactions",
            .es: "Microinteracciones"
        ],
        "mode.micro.subtitle": [
            .ptBR: "Liquid Glass, Metal, SpriteKit e 3D",
            .en: "Liquid Glass, Metal, SpriteKit & 3D",
            .es: "Liquid Glass, Metal, SpriteKit y 3D"
        ],
        "mode.app_icons": [
            .ptBR: "Ícones do App",
            .en: "App Icons",
            .es: "Íconos de App"
        ],
        "mode.app_icons.subtitle": [
            .ptBR: "Variantes Original, Dark e Tinted",
            .en: "Original, Dark and Tinted variants",
            .es: "Variantes Original, Dark y Tinted"
        ],
        "mode.export": [
            .ptBR: "Exportar Código",
            .en: "Export Code",
            .es: "Exportar Código"
        ],
        "mode.export.subtitle": [
            .ptBR: "Gerar e copiar código SwiftUI",
            .en: "Generate and copy SwiftUI code",
            .es: "Generar y copiar código SwiftUI"
        ],
        "mode.group.studio": [
            .ptBR: "ESTÚDIO",
            .en: "STUDIO",
            .es: "ESTUDIO"
        ],
        "mode.group.stages": [
            .ptBR: "PALCOS",
            .en: "STAGE VIEWS",
            .es: "ESCENARIOS"
        ],
        "surface.layer": [
            .ptBR: "Camada de Superfície",
            .en: "Surface Layer",
            .es: "Capa de Superficie"
        ],
        "surface.card_component": [
            .ptBR: "Componente de Cartão",
            .en: "Card Component",
            .es: "Componente de Tarjeta"
        ],
        "surface.action": [
            .ptBR: "Ação",
            .en: "Action",
            .es: "Acción"
        ],
        "surface.elevated_popover": [
            .ptBR: "Popover Elevado",
            .en: "Elevated Popover",
            .es: "Popover Elevado"
        ],
        "role.primary": [
            .ptBR: "Primária",
            .en: "Primary",
            .es: "Primaria"
        ],
        "role.secondary": [
            .ptBR: "Secundária",
            .en: "Secondary",
            .es: "Secundaria"
        ],
        "role.accent": [
            .ptBR: "Destaque",
            .en: "Accent",
            .es: "Acento"
        ],
        "role.background": [
            .ptBR: "Fundo",
            .en: "Background",
            .es: "Fondo"
        ],
        "role.surface": [
            .ptBR: "Superfície",
            .en: "Surface",
            .es: "Superficie"
        ],
        "role.textPrimary": [
            .ptBR: "Texto",
            .en: "Text",
            .es: "Texto"
        ],
        "about.menu.title": [
            .ptBR: "Sobre o VibeUI",
            .en: "About VibeUI",
            .es: "Acerca de VibeUI"
        ],
        "about.version": [
            .ptBR: "Versão %@",
            .en: "Version %@",
            .es: "Versión %@"
        ],
        "about.description": [
            .ptBR: "Estúdio nativo para criação de paletas OKLCH, validação de superfícies, visualização 3D no MapKit, variantes de ícones iOS e exportação de código SwiftUI.",
            .en: "Native studio for OKLCH palettes, surface hierarchy previews, 3D MapKit scenes, iOS icon variants, and SwiftUI code export.",
            .es: "Estudio nativo para paletas OKLCH, jerarquía de superficies, escenas 3D en MapKit, variantes de íconos iOS y exportación de código SwiftUI."
        ],
        "common.copied": [
            .ptBR: "Copiado!",
            .en: "Copied!",
            .es: "¡Copiado!"
        ],
        "common.view_and_copy_code": [
            .ptBR: "Ver e copiar código",
            .en: "View and copy code",
            .es: "Ver y copiar código"
        ],
        "common.hide": [
            .ptBR: "Ocultar",
            .en: "Hide",
            .es: "Ocultar"
        ],
        "common.hide_code": [
            .ptBR: "Ocultar código",
            .en: "Hide code",
            .es: "Ocultar código"
        ],
        "common.expanded": [
            .ptBR: "Expandido",
            .en: "Expanded",
            .es: "Expandido"
        ],
        "common.collapsed": [
            .ptBR: "Recolhido",
            .en: "Collapsed",
            .es: "Contraído"
        ],
        "catalog.empty": [
            .ptBR: "Nenhum item encontrado. Limpe a busca ou os filtros.",
            .en: "Nothing found. Clear the search or the filters.",
            .es: "Nada encontrado. Borra la búsqueda o los filtros."
        ],
        "common.clear_search": [
            .ptBR: "Limpar busca",
            .en: "Clear search",
            .es: "Borrar búsqueda"
        ],
        "palette.sync_dark": [
            .ptBR: "Gerar variante escura deste token",
            .en: "Generate the dark variant of this token",
            .es: "Generar la variante oscura de este token"
        ],
        "preview.toggle_wallpaper": [
            .ptBR: "Alternar papel de parede do iPhone",
            .en: "Toggle the iPhone wallpaper",
            .es: "Alternar el fondo del iPhone"
        ],
        "preview.play": [
            .ptBR: "Reproduzir animação",
            .en: "Play animation",
            .es: "Reproducir animación"
        ],
        "preview.pause": [
            .ptBR: "Pausar animação",
            .en: "Pause animation",
            .es: "Pausar animación"
        ],
        "image.error": [
            .ptBR: "Não foi possível ler a imagem selecionada.",
            .en: "Could not read the selected image.",
            .es: "No se pudo leer la imagen seleccionada."
        ],
        "image.extracting": [
            .ptBR: "Extraindo cores da imagem",
            .en: "Extracting colors from image",
            .es: "Extrayendo colores de la imagen"
        ],
        "image.apply_palette": [
            .ptBR: "Aplicar paleta da imagem",
            .en: "Apply image palette",
            .es: "Aplicar paleta de la imagen"
        ],
        "image.applied": [
            .ptBR: "Paleta da imagem aplicada",
            .en: "Image palette applied",
            .es: "Paleta de la imagen aplicada"
        ],
        "image.imported": [
            .ptBR: "Paleta extraída da imagem (%d tokens)",
            .en: "Palette extracted from image (%d tokens)",
            .es: "Paleta extraída de la imagen (%d tokens)"
        ],
        "palette.column.light": [
            .ptBR: "Claro",
            .en: "Light",
            .es: "Claro"
        ],
        "palette.column.dark": [
            .ptBR: "Escuro",
            .en: "Dark",
            .es: "Oscuro"
        ],
        "palette.empty": [
            .ptBR: "Nenhum token corresponde à busca ou ao filtro.",
            .en: "No token matches the search or filter.",
            .es: "Ningún token coincide con la búsqueda o el filtro."
        ],
        "palette.save": [
            .ptBR: "Salvar",
            .en: "Save",
            .es: "Guardar"
        ],
        "palette.save_as": [
            .ptBR: "Salvar como…",
            .en: "Save As…",
            .es: "Guardar como…"
        ],
        "palette.open": [
            .ptBR: "Abrir…",
            .en: "Open…",
            .es: "Abrir…"
        ],
        "palette.saved": [
            .ptBR: "Paleta salva",
            .en: "Palette saved",
            .es: "Paleta guardada"
        ],
        "palette.saved_at": [
            .ptBR: "Salva às %@",
            .en: "Saved at %@",
            .es: "Guardada a las %@"
        ],
        "palette.not_saved": [
            .ptBR: "Alterações ainda não salvas",
            .en: "Changes not saved yet",
            .es: "Cambios aún no guardados"
        ],
        "palette.loaded": [
            .ptBR: "Paleta carregada",
            .en: "Palette loaded",
            .es: "Paleta cargada"
        ],
        "palette.load_error": [
            .ptBR: "Não foi possível abrir essa paleta",
            .en: "Could not open that palette",
            .es: "No se pudo abrir esa paleta"
        ],
        "surface.mode.light_upper": [
            .ptBR: "MODO CLARO",
            .en: "LIGHT MODE",
            .es: "MODO CLARO"
        ],
        "surface.mode.dark_upper": [
            .ptBR: "MODO ESCURO",
            .en: "DARK MODE",
            .es: "MODO OSCURO"
        ],
        "animations.cat.metalShaders": [
            .ptBR: "Shaders de GPU Metal",
            .en: "Metal GPU Shaders",
            .es: "Shaders de GPU Metal"
        ],
        "animations.cat.spriteKitPhysics": [
            .ptBR: "Física SpriteKit",
            .en: "SpriteKit Physics",
            .es: "Física SpriteKit"
        ],
        "animations.cat.coreAnimation": [
            .ptBR: "Camadas Core Animation",
            .en: "Core Animation Layers",
            .es: "Capas Core Animation"
        ],
        "animations.cat.realityKit3D": [
            .ptBR: "Espacial 3D SceneKit",
            .en: "SceneKit 3D Spatial",
            .es: "Espacial 3D SceneKit"
        ],
        "animations.cat.aurora": [
            .ptBR: "Aurora e Céu",
            .en: "Aurora & Sky",
            .es: "Aurora y Cielo"
        ],
        "animations.cat.mesh": [
            .ptBR: "Malha e Fluido",
            .en: "Mesh & Fluid",
            .es: "Malla y Fluido"
        ],
        "animations.cat.kinetic": [
            .ptBR: "Cinética e Espacial",
            .en: "Kinetic & Spatial",
            .es: "Cinética y Espacial"
        ],
        "animations.cat.particles": [
            .ptBR: "Partículas e Editorial",
            .en: "Particles & Editorial",
            .es: "Partículas y Editorial"
        ],
        "micro.cat.liquidGlass": [
            .ptBR: "Vidro Líquido",
            .en: "Liquid Glass",
            .es: "Vidrio Líquido"
        ],
        "micro.cat.navigation": [
            .ptBR: "Navegação",
            .en: "Navigation",
            .es: "Navegación"
        ],
        "micro.cat.commerce": [
            .ptBR: "Comércio e Mídia",
            .en: "Commerce & Media",
            .es: "Comercio y Medios"
        ],
        "micro.cat.feedback": [
            .ptBR: "Feedback e Física",
            .en: "Feedback & Physics",
            .es: "Feedback y Física"
        ],
        "micro.cat.controls": [
            .ptBR: "Controles",
            .en: "Controls",
            .es: "Controles"
        ],
        "micro.cat.symbols": [
            .ptBR: "Símbolos",
            .en: "Symbols",
            .es: "Símbolos"
        ],
        "micro.cat.openSource": [
            .ptBR: "Artesanato de Código Aberto",
            .en: "Open-Source Craft",
            .es: "Artesanía de Código Abierto"
        ],
        "map.lat_placeholder": [
            .ptBR: "Lat",
            .en: "Lat",
            .es: "Lat"
        ],
        "map.lon_placeholder": [
            .ptBR: "Lon",
            .en: "Lon",
            .es: "Lon"
        ],
        "palette.error.version": [
            .ptBR: "Versão de formato de paleta não suportada: %d.",
            .en: "Unsupported palette format version %d.",
            .es: "Versión de formato de paleta no compatible: %d."
        ],
        "palette.error.empty": [
            .ptBR: "A paleta não tem tokens.",
            .en: "Palette has no tokens.",
            .es: "La paleta no tiene tokens."
        ],
        "font.error.unsupported_format": [
            .ptBR: "Esta fonte não pode ser usada aqui. Escolha outro arquivo de fonte ou converta a fonte antes de importar.",
            .en: "This font cannot be used here. Choose another font file or convert the font before importing.",
            .es: "Esta fuente no se puede usar aquí. Elige otro archivo de fuente o convierte la fuente antes de importarla."
        ],
        "font.error.registration_failed": [
            .ptBR: "Não foi possível registrar a fonte: %@",
            .en: "Could not register the font: %@",
            .es: "No se pudo registrar la fuente: %@"
        ],
        "font.error.no_descriptor": [
            .ptBR: "O arquivo não contém nenhuma fonte utilizável.",
            .en: "The file contains no usable font.",
            .es: "El archivo no contiene ninguna fuente utilizable."
        ],
        "font.error.unknown": [
            .ptBR: "erro desconhecido",
            .en: "unknown error",
            .es: "error desconocido"
        ],
        "surface.oklch_values": [
            .ptBR: "L %.0f%% • C %.2f",
            .en: "L %.0f%% • C %.2f",
            .es: "L %.0f%% • C %.2f"
        ],
        "engine.swiftui_canvas": [
            .ptBR: "Canvas SwiftUI",
            .en: "SwiftUI Canvas",
            .es: "Canvas SwiftUI"
        ],
        "engine.core_animation": [
            .ptBR: "Core Animation",
            .en: "Core Animation",
            .es: "Core Animation"
        ],
        "engine.metal": [
            .ptBR: "GPU Metal",
            .en: "Metal GPU",
            .es: "GPU Metal"
        ],
        "engine.spritekit": [
            .ptBR: "Física SpriteKit",
            .en: "SpriteKit Physics",
            .es: "Física SpriteKit"
        ],
        "engine.realitykit": [
            .ptBR: "SceneKit 3D",
            .en: "SceneKit 3D",
            .es: "SceneKit 3D"
        ],
        "surface.bg_plus_one": [
            .ptBR: "BG +1",
            .en: "BG +1",
            .es: "BG +1"
        ],
        "surface.ok_badge": [
            .ptBR: "OK",
            .en: "OK",
            .es: "OK"
        ],
        "micro.hold": [
            .ptBR: "Segure",
            .en: "Hold",
            .es: "Mantén"
        ],
        "micro.notification_item": [
            .ptBR: "Notificação #%d",
            .en: "Notification #%d",
            .es: "Notificación #%d"
        ],
        "animations.preset.1.title": [
            .ptBR: "Refração em Vidro Líquido",
            .en: "Liquid Glass Refraction",
            .es: "Refracción en Vidrio Líquido"
        ],
        "animations.preset.1.subtitle": [
            .ptBR: "Refração cáustica em vidro líquido com shader Metal",
            .en: "Caustic refraction in liquid glass with a Metal shader",
            .es: "Refracción cáustica en vidrio líquido con shader Metal"
        ],
        "animations.preset.2.title": [
            .ptBR: "Curvas de Nível Topográficas",
            .en: "Topographic Contour Lines",
            .es: "Curvas de Nivel Topográficas"
        ],
        "animations.preset.2.subtitle": [
            .ptBR: "Linhas de nível reais extraídas de um campo de altura suave",
            .en: "Real iso-lines extracted from a smooth height field",
            .es: "Líneas de nivel reales de un campo de altura suave"
        ],
        "animations.preset.3.title": [
            .ptBR: "Células de Voronoi em Deriva",
            .en: "Drifting Voronoi Cells",
            .es: "Celdas de Voronoi a la Deriva"
        ],
        "animations.preset.3.subtitle": [
            .ptBR: "Células reais por distância ao sítio mais próximo, com bordas suaves",
            .en: "Real nearest-site cells with soft edges",
            .es: "Celdas reales por distancia al sitio más cercano, con bordes suaves"
        ],
        "animations.preset.4.title": [
            .ptBR: "Metaballs com Raymarching",
            .en: "Raymarched Metaballs",
            .es: "Metaballs con Raymarching"
        ],
        "animations.preset.4.subtitle": [
            .ptBR: "Esferas orgânicas fluidas com raymarching",
            .en: "Organic fluid spheres with raymarching",
            .es: "Esferas orgánicas fluidas con raymarching"
        ],
        "animations.preset.5.title": [
            .ptBR: "Fitas de Seda",
            .en: "Silk Ribbons",
            .es: "Cintas de Seda"
        ],
        "animations.preset.5.subtitle": [
            .ptBR: "Fitas largas com largura, dobra e brilho ao longo da curva",
            .en: "Wide ribbons with width, fold shading and sheen along the curve",
            .es: "Cintas anchas con ancho, pliegue y brillo a lo largo de la curva"
        ],
        "animations.preset.6.title": [
            .ptBR: "Prisma Cáustico de Cristal",
            .en: "Crystal Caustic Prism",
            .es: "Prisma Cáustico de Cristal"
        ],
        "animations.preset.6.subtitle": [
            .ptBR: "Padrão cáustico cristalino com dispersão",
            .en: "Crystalline caustic pattern with dispersion",
            .es: "Patrón cáustico cristalino con dispersión"
        ],
        "animations.preset.7.title": [
            .ptBR: "Gradiente Mesh em Canvas",
            .en: "Canvas Mesh Gradient",
            .es: "Gradiente Mesh en Canvas"
        ],
        "animations.preset.7.subtitle": [
            .ptBR: "Campo de cor bicúbico amostrado em grade, sem exigir sistema novo",
            .en: "Bicubic color field sampled on a grid, no new OS required",
            .es: "Campo de color bicúbico muestreado en cuadrícula, sin exigir un sistema nuevo"
        ],
        "animations.preset.8.title": [
            .ptBR: "Gradiente com Grão",
            .en: "Grain Gradient Field",
            .es: "Gradiente con Grano"
        ],
        "animations.preset.8.subtitle": [
            .ptBR: "Gradiente suave com grão de filme sutil gerado na GPU",
            .en: "Soft gradient with subtle film grain generated on the GPU",
            .es: "Gradiente suave con grano de película sutil generado en la GPU"
        ],
        "animations.preset.9.title": [
            .ptBR: "Turbulência Fluida Curl",
            .en: "Curl Fluid Turbulence",
            .es: "Turbulencia Fluida Curl"
        ],
        "animations.preset.9.subtitle": [
            .ptBR: "Turbulência fluida por campo curl noise",
            .en: "Fluid turbulence from a curl noise field",
            .es: "Turbulencia fluida por campo curl noise"
        ],
        "animations.preset.10.title": [
            .ptBR: "Onda de Matriz de Pontos",
            .en: "Dot Matrix Wave",
            .es: "Onda de Matriz de Puntos"
        ],
        "animations.preset.10.subtitle": [
            .ptBR: "Grade de pontos cujo raio segue uma onda radial lenta",
            .en: "Dot grid whose radius follows a slow radial wave",
            .es: "Cuadrícula de puntos cuyo radio sigue una onda radial lenta"
        ],
        "animations.preset.11.title": [
            .ptBR: "Anéis de Interferência",
            .en: "Interference Rings",
            .es: "Anillos de Interferencia"
        ],
        "animations.preset.11.subtitle": [
            .ptBR: "Anéis de duas fontes que se cruzam e criam padrão de interferência",
            .en: "Rings from two sources crossing into an interference pattern",
            .es: "Anillos de dos fuentes que se cruzan y crean un patrón de interferencia"
        ],
        "animations.preset.12.title": [
            .ptBR: "Vórtice de Poeira Estelar",
            .en: "Stardust Vortex",
            .es: "Vórtice de Polvo Estelar"
        ],
        "animations.preset.12.subtitle": [
            .ptBR: "Vórtice de partículas com gravidade e arrasto",
            .en: "Particle vortex with gravity and drag",
            .es: "Vórtice de partículas con gravedad y arrastre"
        ],
        "animations.preset.13.title": [
            .ptBR: "Rede de Constelação",
            .en: "Constellation Network",
            .es: "Red de Constelación"
        ],
        "animations.preset.13.subtitle": [
            .ptBR: "Pontos em deriva ligados quando estão perto, como um grafo vivo",
            .en: "Drifting points linked when close, like a living graph",
            .es: "Puntos a la deriva unidos cuando están cerca, como un grafo vivo"
        ],
        "animations.preset.14.title": [
            .ptBR: "Canhão de Confete",
            .en: "Confetti Cannon",
            .es: "Cañón de Confeti"
        ],
        "animations.preset.14.subtitle": [
            .ptBR: "Disparo físico de fragmentos coloridos",
            .en: "Physical burst of colorful fragments",
            .es: "Disparo físico de fragmentos coloridos"
        ],
        "animations.preset.15.title": [
            .ptBR: "Chuva Suave",
            .en: "Gentle Rain Streaks",
            .es: "Lluvia Suave"
        ],
        "animations.preset.15.subtitle": [
            .ptBR: "Fios de chuva inclinados com cabeça luminosa e rastro que apaga",
            .en: "Slanted rain streaks with a bright head and fading trail",
            .es: "Hilos de lluvia inclinados con cabeza luminosa y estela que se desvanece"
        ],
        "animations.preset.16.title": [
            .ptBR: "Barras de Equalizador Ambiente",
            .en: "Ambient Equalizer Bars",
            .es: "Barras de Ecualizador Ambiente"
        ],
        "animations.preset.16.subtitle": [
            .ptBR: "Barras arredondadas com alturas somando senoides em ritmos distintos",
            .en: "Rounded bars whose heights sum sines at distinct rhythms",
            .es: "Barras redondeadas con alturas de senoides en ritmos distintos"
        ],
        "animations.preset.17.title": [
            .ptBR: "Traço de Lissajous",
            .en: "Lissajous Trace",
            .es: "Trazo de Lissajous"
        ],
        "animations.preset.17.subtitle": [
            .ptBR: "Curva de Lissajous desenhada por uma cabeça luminosa com rastro",
            .en: "Lissajous curve drawn by a bright head with a fading trail",
            .es: "Curva de Lissajous dibujada por una cabeza luminosa con estela"
        ],
        "animations.preset.18.title": [
            .ptBR: "Flor de Filotaxia",
            .en: "Phyllotaxis Bloom",
            .es: "Flor de Filotaxis"
        ],
        "animations.preset.18.subtitle": [
            .ptBR: "Pontos no ângulo áureo que abrem e respiram como uma flor",
            .en: "Golden-angle points opening and breathing like a flower",
            .es: "Puntos en ángulo áureo que se abren y respiran como una flor"
        ],
        "animations.preset.19.title": [
            .ptBR: "Pulso de Favo de Mel",
            .en: "Honeycomb Pulse",
            .es: "Pulso de Panal"
        ],
        "animations.preset.19.subtitle": [
            .ptBR: "Grade hexagonal real com onda de brilho atravessando as células",
            .en: "Real hexagonal grid with a brightness wave crossing the cells",
            .es: "Cuadrícula hexagonal real con onda de brillo en las celdas"
        ],
        "animations.preset.20.title": [
            .ptBR: "Halo Replicador",
            .en: "Replicator Halo",
            .es: "Halo Replicador"
        ],
        "animations.preset.20.subtitle": [
            .ptBR: "Anel replicado com fase escalonada",
            .en: "Replicated ring with staggered phase",
            .es: "Anillo replicado con fase escalonada"
        ],
        "animations.preset.21.title": [
            .ptBR: "Campo de Cubos Isométricos",
            .en: "Isometric Cube Field",
            .es: "Campo de Cubos Isométricos"
        ],
        "animations.preset.21.subtitle": [
            .ptBR: "Cubos isométricos com três faces sombreadas e alturas em onda",
            .en: "Isometric cubes with three shaded faces and wave heights",
            .es: "Cubos isométricos con tres caras sombreadas y alturas en onda"
        ],
        "animations.preset.22.title": [
            .ptBR: "Faixas Diagonais de Luz",
            .en: "Diagonal Light Bands",
            .es: "Bandas Diagonales de Luz"
        ],
        "animations.preset.22.subtitle": [
            .ptBR: "Faixas diagonais largas e suaves deslizando devagar",
            .en: "Wide soft diagonal bands sliding slowly",
            .es: "Bandas diagonales anchas y suaves deslizándose despacio"
        ],
        "animations.preset.23.title": [
            .ptBR: "Grade em Perspectiva",
            .en: "Perspective Grid Floor",
            .es: "Cuadrícula en Perspectiva"
        ],
        "animations.preset.23.subtitle": [
            .ptBR: "Chão em grade com ponto de fuga e linhas avançando ao horizonte",
            .en: "Grid floor with vanishing point and lines advancing to the horizon",
            .es: "Suelo en cuadrícula con punto de fuga y líneas hacia el horizonte"
        ],
        "animations.preset.24.title": [
            .ptBR: "Pilha de Cartões de Vidro",
            .en: "Glass Card Stack",
            .es: "Pila de Tarjetas de Vidrio"
        ],
        "animations.preset.24.subtitle": [
            .ptBR: "Pilha de cartões translúcidos em profundidade",
            .en: "Stack of translucent cards in depth",
            .es: "Pila de tarjetas translúcidas en profundidad"
        ],
        "animations.preset.25.title": [
            .ptBR: "Carrossel 3D de Cartões",
            .en: "3D Card Carousel",
            .es: "Carrusel 3D de Tarjetas"
        ],
        "animations.preset.25.subtitle": [
            .ptBR: "Carrossel espacial de cartões em perspectiva",
            .en: "Spatial card carousel in perspective",
            .es: "Carrusel espacial de tarjetas en perspectiva"
        ],
        "animations.preset.26.title": [
            .ptBR: "Dupla Hélice de Nós",
            .en: "Double Helix Nodes",
            .es: "Doble Hélice de Nudos"
        ],
        "animations.preset.26.subtitle": [
            .ptBR: "Duas fitas senoidais com nós e degraus, profundidade por escala",
            .en: "Two sine strands with nodes and rungs, depth by scale",
            .es: "Dos hebras senoidales con nudos y peldaños, profundidad por escala"
        ],
        "animations.preset.27.title": [
            .ptBR: "Onda Líquida de Bézier",
            .en: "Bézier Liquid Wave",
            .es: "Onda Líquida de Bézier"
        ],
        "animations.preset.27.subtitle": [
            .ptBR: "Ondas Bézier fluidas em camadas",
            .en: "Fluid Bézier waves in layers",
            .es: "Ondas Bézier fluidas en capas"
        ],
        "animations.preset.28.title": [
            .ptBR: "Curva de Nó Toroidal",
            .en: "Torus Knot Curve",
            .es: "Curva de Nudo Toroidal"
        ],
        "animations.preset.28.subtitle": [
            .ptBR: "Projeção paramétrica real de um nó toroidal com espessura por profundidade",
            .en: "Real parametric projection of a torus knot with depth thickness",
            .es: "Proyección paramétrica real de un nudo toroidal con grosor por profundidad"
        ],
        "animations.preset.29.title": [
            .ptBR: "Bokeh Suave em Deriva",
            .en: "Soft Bokeh Drift",
            .es: "Bokeh Suave a la Deriva"
        ],
        "animations.preset.29.subtitle": [
            .ptBR: "Discos desfocados em camadas com parallax lento",
            .en: "Blurred discs in layers with slow parallax",
            .es: "Discos desenfocados en capas con paralaje lento"
        ],
        "animations.preset.30.title": [
            .ptBR: "Horizonte de Colunas",
            .en: "Column Skyline",
            .es: "Horizonte de Columnas"
        ],
        "animations.preset.30.subtitle": [
            .ptBR: "Colunas verticais com alturas de ruído suave, como um gráfico vivo",
            .en: "Vertical columns with smooth-noise heights, like a living chart",
            .es: "Columnas verticales con alturas de ruido suave, como un gráfico vivo"
        ],
        "animations.preset.31.title": [
            .ptBR: "Forma de Onda Radial",
            .en: "Radial Waveform",
            .es: "Forma de Onda Radial"
        ],
        "animations.preset.31.subtitle": [
            .ptBR: "Barras radiais ao redor de um centro calmo, como um pulso de áudio",
            .en: "Radial bars around a calm center, like an audio pulse",
            .es: "Barras radiales alrededor de un centro tranquilo, como un pulso de audio"
        ],
        "animations.preset.32.title": [
            .ptBR: "Globo Holográfico",
            .en: "Holographic Globe",
            .es: "Globo Holográfico"
        ],
        "animations.preset.32.subtitle": [
            .ptBR: "Globo wireframe holográfico com anel orbital",
            .en: "Holographic wireframe globe with an orbital ring",
            .es: "Globo wireframe holográfico con anillo orbital"
        ],
        "animations.preset.33.title": [
            .ptBR: "Brilho do Amanhecer",
            .en: "Dawn Horizon Glow",
            .es: "Brillo del Amanecer"
        ],
        "animations.preset.33.subtitle": [
            .ptBR: "Disco solar subindo devagar sobre faixas de horizonte em camadas",
            .en: "Sun disc rising slowly over layered horizon bands",
            .es: "Disco solar subiendo despacio sobre bandas de horizonte"
        ],
        "animations.preset.34.title": [
            .ptBR: "Cordilheiras em Camadas",
            .en: "Layered Mountain Ridges",
            .es: "Cordilleras en Capas"
        ],
        "animations.preset.34.subtitle": [
            .ptBR: "Silhuetas de montanhas com parallax e neve nos picos altos",
            .en: "Mountain silhouettes with parallax and snow on high peaks",
            .es: "Siluetas de montañas con paralaje y nieve en los picos altos"
        ],
        "animations.preset.35.title": [
            .ptBR: "Anéis Armilares",
            .en: "Armillary Rings",
            .es: "Anillos Armilares"
        ],
        "animations.preset.35.subtitle": [
            .ptBR: "Três elipses inclinadas girando como um instrumento astronômico",
            .en: "Three tilted ellipses rotating like an astronomical instrument",
            .es: "Tres elipses inclinadas girando como un instrumento astronómico"
        ],
        "animations.preset.36.title": [
            .ptBR: "Cáusticas do Oceano",
            .en: "Ocean Caustics",
            .es: "Cáusticas del Océano"
        ],
        "animations.preset.36.subtitle": [
            .ptBR: "Rede de luz de piscina por células de Voronoi na GPU",
            .en: "Pool light web from Voronoi cells on the GPU",
            .es: "Red de luz de piscina por celdas de Voronoi en la GPU"
        ],
        "animations.preset.37.title": [
            .ptBR: "Feixes de Prisma",
            .en: "Prism Light Beams",
            .es: "Haces de Prisma"
        ],
        "animations.preset.37.subtitle": [
            .ptBR: "Feixe entrando num prisma e abrindo em leque de cores da paleta",
            .en: "Beam entering a prism and fanning into palette colors",
            .es: "Haz entrando en un prisma y abriéndose en abanico de colores de la paleta"
        ],
        "animations.preset.38.title": [
            .ptBR: "Campo de Estrelas em Parallax",
            .en: "Starfield Parallax",
            .es: "Campo de Estrellas en Paralaje"
        ],
        "animations.preset.38.subtitle": [
            .ptBR: "Estrelas em três camadas com cintilação e deriva lenta",
            .en: "Stars in three layers with twinkle and slow drift",
            .es: "Estrellas en tres capas con centelleo y deriva lenta"
        ],
        "animations.preset.39.title": [
            .ptBR: "Anel de Marcadores do Relógio",
            .en: "Clock Tick Ring",
            .es: "Anillo de Marcas del Reloj"
        ],
        "animations.preset.39.subtitle": [
            .ptBR: "Sessenta marcadores com arco de progresso e ponteiro varrendo",
            .en: "Sixty tick marks with progress arc and sweeping hand",
            .es: "Sesenta marcas con arco de progreso y aguja barriendo"
        ],
        "animations.preset.40.title": [
            .ptBR: "Anéis de Óleo na Água",
            .en: "Oil on Water Rings",
            .es: "Anillos de Aceite en el Agua"
        ],
        "animations.preset.40.subtitle": [
            .ptBR: "Gotas que nascem, expandem anéis finos e somem em ciclo",
            .en: "Drops that appear, expand thin rings and fade in cycle",
            .es: "Gotas que aparecen, expanden anillos finos y desaparecen"
        ],
        "animations.preset.41.title": [
            .ptBR: "Ramificações de Delta",
            .en: "River Delta Branches",
            .es: "Ramificaciones de Delta"
        ],
        "animations.preset.41.subtitle": [
            .ptBR: "Rio que se ramifica recursivamente até virar delta",
            .en: "River branching recursively into a delta",
            .es: "Río que se ramifica recursivamente hasta ser delta"
        ],
        "animations.preset.42.title": [
            .ptBR: "Grades de Moiré",
            .en: "Moiré Line Gratings",
            .es: "Rejillas de Moiré"
        ],
        "animations.preset.42.subtitle": [
            .ptBR: "Duas grades de linhas em ângulos próximos gerando moiré real",
            .en: "Two line gratings at near angles creating real moiré",
            .es: "Dos rejillas de líneas en ángulos cercanos creando moiré real"
        ],
        "animations.preset.43.title": [
            .ptBR: "Mandala Caleidoscópio",
            .en: "Kaleidoscope Mandala",
            .es: "Mandala Caleidoscopio"
        ],
        "animations.preset.43.subtitle": [
            .ptBR: "Motivo de pétala repetido com rotação e espelho em doze setores",
            .en: "Petal motif repeated with rotation and mirror in twelve sectors",
            .es: "Motivo de pétalo repetido con rotación y espejo en doce sectores"
        ],
        "animations.preset.44.title": [
            .ptBR: "Ondulação de Ladrilhos Isométricos",
            .en: "Isometric Tile Ripple",
            .es: "Ondulación de Baldosas Isométricas"
        ],
        "animations.preset.44.subtitle": [
            .ptBR: "Ladrilhos losango planos que sobem e acendem em ondulação",
            .en: "Flat diamond tiles rising and lighting in a ripple",
            .es: "Baldosas rombo planas que suben e iluminan en ondulación"
        ],
        "animations.preset.45.title": [
            .ptBR: "Facetas Low Poly",
            .en: "Low Poly Facets",
            .es: "Facetas Low Poly"
        ],
        "animations.preset.45.subtitle": [
            .ptBR: "Malha triangular com sombreamento que muda como luz em papel dobrado",
            .en: "Triangular mesh shading like light on folded paper",
            .es: "Malla triangular con sombreado como luz en papel doblado"
        ],
        "animations.preset.46.title": [
            .ptBR: "Linhas de Campo de Dipolo",
            .en: "Dipole Field Lines",
            .es: "Líneas de Campo de Dipolo"
        ],
        "animations.preset.46.subtitle": [
            .ptBR: "Linhas de campo integradas de um dipolo com dois polos reais",
            .en: "Integrated field lines of a dipole with two real poles",
            .es: "Líneas de campo integradas de un dipolo con dos polos reales"
        ],
        "animations.preset.47.title": [
            .ptBR: "Raios de Luz Subaquáticos",
            .en: "Underwater Light Rays",
            .es: "Rayos de Luz Subacuáticos"
        ],
        "animations.preset.47.subtitle": [
            .ptBR: "Feixes de luz descendo da superfície e balançando devagar",
            .en: "Light shafts descending from the surface and swaying slowly",
            .es: "Haces de luz descendiendo de la superficie y balanceándose despacio"
        ],
        "animations.preset.48.title": [
            .ptBR: "Painéis de Vitral",
            .en: "Stained Glass Panels",
            .es: "Paneles de Vitral"
        ],
        "animations.preset.48.subtitle": [
            .ptBR: "Retângulos subdivididos recursivamente como vitral com chumbo",
            .en: "Recursively subdivided rectangles like leaded stained glass",
            .es: "Rectángulos subdivididos recursivamente como vitral con plomo"
        ],
        "animations.preset.49.title": [
            .ptBR: "Colunas de Fluxo de Dados",
            .en: "Data Stream Columns",
            .es: "Columnas de Flujo de Datos"
        ],
        "animations.preset.49.subtitle": [
            .ptBR: "Traços arredondados caindo em colunas com velocidades próprias",
            .en: "Rounded dashes falling in columns at their own speeds",
            .es: "Trazos redondeados cayendo en columnas con velocidades propias"
        ],
        "animations.preset.50.title": [
            .ptBR: "Brilho da Coroa do Eclipse",
            .en: "Eclipse Corona Glow",
            .es: "Brillo de la Corona del Eclipse"
        ],
        "animations.preset.50.subtitle": [
            .ptBR: "Disco escuro com coroa de raios finos pulsando devagar",
            .en: "Dark disc with a corona of fine rays pulsing slowly",
            .es: "Disco oscuro con corona de rayos finos pulsando despacio"
        ],
        "animations.preset.51.title": [
            .ptBR: "Fios Tecidos",
            .en: "Woven Threads",
            .es: "Hilos Tejidos"
        ],
        "animations.preset.51.subtitle": [
            .ptBR: "Fios horizontais e verticais ondulando e se cruzando como tecido",
            .en: "Horizontal and vertical threads waving and crossing like fabric",
            .es: "Hilos horizontales y verticales ondulando como tejido"
        ],
        "animations.preset.52.title": [
            .ptBR: "Cordas de Onda Estacionária",
            .en: "Standing Wave Strings",
            .es: "Cuerdas de Onda Estacionaria"
        ],
        "animations.preset.52.subtitle": [
            .ptBR: "Cordas horizontais vibrando com nós fixos, como instrumento",
            .en: "Horizontal strings vibrating with fixed nodes, like an instrument",
            .es: "Cuerdas horizontales vibrando con nodos fijos, como un instrumento"
        ],
        "animations.preset.53.title": [
            .ptBR: "Pulso de Grafo de Nós",
            .en: "Node Graph Pulse",
            .es: "Pulso de Grafo de Nodos"
        ],
        "animations.preset.53.subtitle": [
            .ptBR: "Grafo fixo com pulsos viajando pelas arestas entre nós",
            .en: "Fixed graph with pulses traveling along edges between nodes",
            .es: "Grafo fijo con pulsos viajando por las aristas entre nodos"
        ],
        "animations.preset.54.title": [
            .ptBR: "Painéis Dobrando",
            .en: "Folding Panels",
            .es: "Paneles Plegándose"
        ],
        "animations.preset.54.subtitle": [
            .ptBR: "Painéis verticais que giram em sequência com sombreamento de dobra",
            .en: "Vertical panels turning in sequence with fold shading",
            .es: "Paneles verticales girando en secuencia con sombreado de pliegue"
        ],
        "animations.preset.55.title": [
            .ptBR: "Campo de Símbolos em Deriva",
            .en: "Symbol Field Drift",
            .es: "Campo de Símbolos a la Deriva"
        ],
        "animations.preset.55.subtitle": [
            .ptBR: "Símbolos do sistema flutuando com onda de opacidade",
            .en: "System symbols floating with an opacity wave",
            .es: "Símbolos del sistema flotando con onda de opacidad"
        ],
        "animations.preset.56.title": [
            .ptBR: "Pílula Líquida que se Transforma",
            .en: "Liquid Pill Morph",
            .es: "Píldora Líquida Transformándose"
        ],
        "animations.preset.56.subtitle": [
            .ptBR: "Forma de pílula grande cujos pontos de controle respiram",
            .en: "Large pill shape whose control points breathe",
            .es: "Forma de píldora grande cuyos puntos de control respiran"
        ],
        "animations.preset.57.title": [
            .ptBR: "Sequência de Formas",
            .en: "Shape Morph Sequence",
            .es: "Secuencia de Formas"
        ],
        "animations.preset.57.subtitle": [
            .ptBR: "Polígono que se transforma entre círculo, quadrado e triângulo por interpolação",
            .en: "Polygon morphing between circle, square and triangle by interpolation",
            .es: "Polígono que cambia entre círculo, cuadrado y triángulo"
        ],
        "animations.preset.58.title": [
            .ptBR: "Placas de Vidro em Camadas",
            .en: "Layered Glass Panes",
            .es: "Placas de Vidrio en Capas"
        ],
        "animations.preset.58.subtitle": [
            .ptBR: "Placas translúcidas diagonais deslizando com reflexo de borda",
            .en: "Diagonal translucent panes sliding with edge reflection",
            .es: "Placas translúcidas diagonales deslizándose con reflejo"
        ],
        "animations.preset.59.title": [
            .ptBR: "Tira Sanfona Dobrada",
            .en: "Accordion Fold Strip",
            .es: "Tira Acordeón Plegada"
        ],
        "animations.preset.59.subtitle": [
            .ptBR: "Tira em zigue-zague com faces claras e escuras de papel dobrado",
            .en: "Zigzag strip with light and dark faces of folded paper",
            .es: "Tira en zigzag con caras claras y oscuras de papel plegado"
        ],
        "animations.preset.60.title": [
            .ptBR: "Molduras em Túnel de Zoom",
            .en: "Zoom Tunnel Frames",
            .es: "Marcos en Túnel de Zoom"
        ],
        "animations.preset.60.subtitle": [
            .ptBR: "Molduras arredondadas nascendo no centro e expandindo em loop",
            .en: "Rounded frames born at the center and expanding in a loop",
            .es: "Marcos redondeados naciendo en el centro y expandiéndose"
        ],
        "animations.preset.61.title": [
            .ptBR: "Linha de Base Ondulante",
            .en: "Traveling Wave Baseline",
            .es: "Línea de Base Ondulante"
        ],
        "animations.preset.61.subtitle": [
            .ptBR: "Onda viajante com ponto surfando a crista e rastro atrás",
            .en: "Traveling wave with a dot surfing the crest and a trail behind",
            .es: "Onda viajante con un punto sobre la cresta y estela detrás"
        ],
        "animations.preset.62.title": [
            .ptBR: "Raios da Aurora Boreal",
            .en: "Northern Lights Rays",
            .es: "Rayos de la Aurora Boreal"
        ],
        "animations.preset.62.subtitle": [
            .ptBR: "Cortinas verticais de luz com raios finos gerados na GPU",
            .en: "Vertical light curtains with fine rays generated on the GPU",
            .es: "Cortinas verticales de luz con rayos finos en la GPU"
        ],
        "micro.preset.1.title": [
            .ptBR: "Pílula Refrativa de Vidro Líquido",
            .en: "Liquid Glass Refractive Pill",
            .es: "Píldora Refractiva de Vidrio Líquido"
        ],
        "micro.preset.1.subtitle": [
            .ptBR: "Cápsula de vidro com shader Metal refrativo e borda especular",
            .en: "Glass pill with a refractive Metal shader and specular rim",
            .es: "Píldora de vidrio con shader Metal refractivo y borde especular"
        ],
        "micro.preset.2.title": [
            .ptBR: "Busca que Expande",
            .en: "Expanding Search Field",
            .es: "Buscador que se Expande"
        ],
        "micro.preset.2.subtitle": [
            .ptBR: "Ícone vira campo com cancelar e limpar",
            .en: "Icon morphs into a field with cancel and clear",
            .es: "El icono se convierte en campo con cancelar y borrar"
        ],
        "micro.preset.3.title": [
            .ptBR: "Assinatura de Metal Holográfico",
            .en: "Holographic Metal Membership",
            .es: "Membresía de Metal Holográfico"
        ],
        "micro.preset.3.subtitle": [
            .ptBR: "Cartão VIP com shader iridiscente de micro-ondulação",
            .en: "VIP card with an iridescent micro-ripple shader",
            .es: "Tarjeta VIP con shader iridiscente de microondulación"
        ],
        "micro.preset.4.title": [
            .ptBR: "Botão Assíncrono com Estados",
            .en: "Async Submit Button States",
            .es: "Botón Asíncrono con Estados"
        ],
        "micro.preset.4.subtitle": [
            .ptBR: "Repouso, carregando, sucesso e erro com nova tentativa",
            .en: "Idle, loading, success and error with retry",
            .es: "Reposo, cargando, éxito y error con reintento"
        ],
        "micro.preset.5.title": [
            .ptBR: "CTA de Vidro com Borda Especular",
            .en: "Specular Rim Glass CTA",
            .es: "CTA de Vidrio con Borde Especular"
        ],
        "micro.preset.5.subtitle": [
            .ptBR: "Botão de vidro com varredura luminosa CAGradientLayer",
            .en: "Glass button with a luminous CAGradientLayer sweep",
            .es: "Botón de vidrio con barrido luminoso CAGradientLayer"
        ],
        "micro.preset.6.title": [
            .ptBR: "Farol Sonar Replicador",
            .en: "Replicator Sonar Beacon",
            .es: "Faro Sonar Replicador"
        ],
        "micro.preset.6.subtitle": [
            .ptBR: "Ondas concêntricas de localização via CAReplicatorLayer",
            .en: "Concentric location waves via CAReplicatorLayer",
            .es: "Ondas concéntricas de localización vía CAReplicatorLayer"
        ],
        "micro.preset.7.title": [
            .ptBR: "Giro 3D de Cartão de Embarque",
            .en: "3D Boarding Pass Flip",
            .es: "Giro 3D de Tarjeta de Embarque"
        ],
        "micro.preset.7.subtitle": [
            .ptBR: "Cartão de embarque com rotação em perspectiva CATransformLayer",
            .en: "Boarding pass with perspective rotation via CATransformLayer",
            .es: "Tarjeta de embarque con rotación en perspectiva CATransformLayer"
        ],
        "micro.preset.8.title": [
            .ptBR: "Toast de Desfazer com Contagem",
            .en: "Undo Delete Toast with Countdown",
            .es: "Aviso de Deshacer con Cuenta Atrás"
        ],
        "micro.preset.8.subtitle": [
            .ptBR: "Excluir, desfazer ou deixar expirar",
            .en: "Delete, undo or let it expire",
            .es: "Eliminar, deshacer o dejar que expire"
        ],
        "micro.preset.9.title": [
            .ptBR: "Lista Reordenável por Arrasto",
            .en: "Drag to Reorder List",
            .es: "Lista Reordenable al Arrastrar"
        ],
        "micro.preset.9.subtitle": [
            .ptBR: "Arraste pela alça, itens abrem espaço",
            .en: "Drag by the handle, rows make room",
            .es: "Arrastra por el asa, las filas hacen espacio"
        ],
        "micro.preset.10.title": [
            .ptBR: "Ações por Deslize na Linha",
            .en: "Swipe Row Actions",
            .es: "Acciones al Deslizar la Fila"
        ],
        "micro.preset.10.subtitle": [
            .ptBR: "Deslize para arquivar ou excluir",
            .en: "Swipe to archive or delete",
            .es: "Desliza para archivar o eliminar"
        ],
        "micro.preset.11.title": [
            .ptBR: "Avaliação por Arrasto nas Estrelas",
            .en: "Star Rating Scrub",
            .es: "Valoración Arrastrando Estrellas"
        ],
        "micro.preset.11.subtitle": [
            .ptBR: "Arraste ou toque para avaliar",
            .en: "Drag or tap to rate",
            .es: "Arrastra o toca para valorar"
        ],
        "micro.preset.12.title": [
            .ptBR: "Faixa de Preço com Dois Controles",
            .en: "Dual Thumb Price Range",
            .es: "Rango de Precio con Dos Controles"
        ],
        "micro.preset.12.subtitle": [
            .ptBR: "Arraste os extremos, valores ao vivo",
            .en: "Drag either end, values update live",
            .es: "Arrastra los extremos, valores en vivo"
        ],
        "micro.preset.13.title": [
            .ptBR: "Traçado da Rota Desenhando sobre a Elevação",
            .en: "Route Trace Drawing Over Elevation",
            .es: "Trazado de la Ruta Dibujándose sobre la Elevación"
        ],
        "micro.preset.13.subtitle": [
            .ptBR: "Telemetria GPS com traçado dinâmico, ritmo e ganho de altitude",
            .en: "GPS telemetry with a dynamic trace, pace and elevation gain",
            .es: "Telemetría GPS con trazado dinámico, ritmo y ganancia de altitud"
        ],
        "micro.preset.14.title": [
            .ptBR: "Progresso de Etapas do Checkout",
            .en: "Checkout Step Progress",
            .es: "Progreso de Pasos de Compra"
        ],
        "micro.preset.14.subtitle": [
            .ptBR: "Etapas concluídas ganham marca, voltar é livre",
            .en: "Finished steps become checks, going back is free",
            .es: "Los pasos terminados se marcan, volver es libre"
        ],
        "micro.preset.15.title": [
            .ptBR: "Pílula de Preço Expandindo no Mapa",
            .en: "Price Pill Expanding on the Map",
            .es: "Píldora de Precio Expandiéndose en el Mapa"
        ],
        "micro.preset.15.subtitle": [
            .ptBR: "Pin de preço que expande para o cartão fotográfico da estadia",
            .en: "Price pin that expands into a photographic stay card",
            .es: "Pin de precio que se expande a tarjeta fotográfica de la estancia"
        ],
        "micro.preset.16.title": [
            .ptBR: "Código de Verificação",
            .en: "One-Time Code Entry",
            .es: "Código de Verificación"
        ],
        "micro.preset.16.subtitle": [
            .ptBR: "As caixas se preenchem, o foco avança, o sucesso confirma",
            .en: "Boxes fill, focus advances, success confirms",
            .es: "Las casillas se llenan, el foco avanza, el éxito confirma"
        ],
        "micro.preset.17.title": [
            .ptBR: "Medidor de Força da Senha",
            .en: "Password Strength Meter",
            .es: "Medidor de Fortaleza de Contraseña"
        ],
        "micro.preset.17.subtitle": [
            .ptBR: "Critérios ao vivo enquanto digita",
            .en: "Live criteria while typing",
            .es: "Criterios en vivo mientras escribes"
        ],
        "micro.preset.18.title": [
            .ptBR: "Interruptor Arrastável",
            .en: "Draggable Toggle Switch",
            .es: "Interruptor Arrastrable"
        ],
        "micro.preset.18.subtitle": [
            .ptBR: "Arraste o botão ou toque, o ícone acompanha",
            .en: "Drag the thumb or tap, icon follows",
            .es: "Arrastra el botón o toca, el icono acompaña"
        ],
        "micro.preset.19.title": [
            .ptBR: "Chips de Filtro Múltiplo",
            .en: "Multi-Select Filter Chips",
            .es: "Chips de Filtro Múltiple"
        ],
        "micro.preset.19.subtitle": [
            .ptBR: "Selecione vários, contador e limpar ao vivo",
            .en: "Pick several, live count and clear",
            .es: "Elige varios, con contador y limpieza en vivo"
        ],
        "micro.preset.20.title": [
            .ptBR: "Aplicar Cupom com Feedback",
            .en: "Coupon Apply Feedback",
            .es: "Aplicar Cupón con Respuesta"
        ],
        "micro.preset.20.subtitle": [
            .ptBR: "O válido desconta; o inválido explica o motivo",
            .en: "Valid discounts, invalid explains",
            .es: "El válido descuenta; el inválido explica el motivo"
        ],
        "micro.preset.21.title": [
            .ptBR: "Onboarding Deslizável",
            .en: "Onboarding Page Swipe",
            .es: "Introducción Deslizable"
        ],
        "micro.preset.21.subtitle": [
            .ptBR: "Arraste as páginas, os pontos acompanham",
            .en: "Drag the pages, dots follow",
            .es: "Arrastra las páginas, los puntos acompañan"
        ],
        "micro.preset.22.title": [
            .ptBR: "Folha de Vidro Fosco com Detent",
            .en: "Frosted Glass Detent Sheet",
            .es: "Hoja de Vidrio Esmerilado con Detent"
        ],
        "micro.preset.22.subtitle": [
            .ptBR: "Gaveta translúcida multicamada com elevação dinâmica",
            .en: "Multilayer translucent drawer with dynamic elevation",
            .es: "Cajón translúcido multicapa con elevación dinámica"
        ],
        "micro.preset.23.title": [
            .ptBR: "Atividade ao Vivo da Dynamic Island",
            .en: "Dynamic Island Live Activity",
            .es: "Actividad en Vivo de Dynamic Island"
        ],
        "micro.preset.23.subtitle": [
            .ptBR: "Expansão fluida da ilha com cronômetro e onda",
            .en: "Fluid island expansion with a timer and wave",
            .es: "Expansión fluida de la isla con cronómetro y onda"
        ],
        "micro.preset.24.title": [
            .ptBR: "Menu por Pressão Longa",
            .en: "Long Press Context Menu",
            .es: "Menú por Pulsación Larga"
        ],
        "micro.preset.24.subtitle": [
            .ptBR: "Segure o cartão, as ações surgem dele",
            .en: "Hold the card, actions grow from it",
            .es: "Mantén la tarjeta, las acciones surgen de ella"
        ],
        "micro.preset.25.title": [
            .ptBR: "Cápsula do Motorista que Expande com a Chegada",
            .en: "Driver Pill Expanding as Arrival Nears",
            .es: "Cápsula del Conductor que se Expande con la Llegada"
        ],
        "micro.preset.25.subtitle": [
            .ptBR: "Cápsula expansível com placa, ETA e progresso",
            .en: "Expandable pill with plate, ETA and progress",
            .es: "Cápsula expandible con placa, ETA y progreso"
        ],
        "micro.preset.26.title": [
            .ptBR: "Barras do Equalizador Pulando com a Música",
            .en: "Equalizer Bars Bouncing With the Music",
            .es: "Barras del Ecualizador Saltando con la Música"
        ],
        "micro.preset.26.subtitle": [
            .ptBR: "Barra de reprodução com espectro e vinil giratório",
            .en: "Playback bar with spectrum and spinning vinyl",
            .es: "Barra de reproducción con espectro y vinilo giratorio"
        ],
        "micro.preset.27.title": [
            .ptBR: "Transformação de Pagamento Biométrico",
            .en: "Biometric Payment Morph",
            .es: "Transformación de Pago Biométrico"
        ],
        "micro.preset.27.subtitle": [
            .ptBR: "Biometria vira selo de pagamento aprovado",
            .en: "Biometrics morph into an approved payment seal",
            .es: "La biometría se convierte en sello de pago aprobado"
        ],
        "micro.preset.28.title": [
            .ptBR: "Check-in Semanal de Hábito",
            .en: "Weekly Habit Check-In",
            .es: "Registro Semanal de Hábito"
        ],
        "micro.preset.28.subtitle": [
            .ptBR: "Toque nos dias, o anel da semana responde",
            .en: "Tap the days, the week ring responds",
            .es: "Toca los días, el anillo semanal responde"
        ],
        "micro.preset.29.title": [
            .ptBR: "Paleta de Comandos com Busca",
            .en: "Command Palette Search",
            .es: "Paleta de Comandos con Búsqueda"
        ],
        "micro.preset.29.subtitle": [
            .ptBR: "Digite para filtrar, setas e Enter executam",
            .en: "Type to filter, arrows and Enter run",
            .es: "Escribe para filtrar, flechas y Enter ejecutan"
        ],
        "micro.preset.30.title": [
            .ptBR: "Barra Lateral Recolhível",
            .en: "Collapsible Sidebar",
            .es: "Barra Lateral Plegable"
        ],
        "micro.preset.30.subtitle": [
            .ptBR: "Recolhe até virar ícones, e a seleção desliza",
            .en: "Collapses to icons, selection slides",
            .es: "Se pliega a iconos, la selección se desliza"
        ],
        "micro.preset.31.title": [
            .ptBR: "Ação de Deslizar para Confirmar",
            .en: "Slide to Confirm Action",
            .es: "Acción de Deslizar para Confirmar"
        ],
        "micro.preset.31.subtitle": [
            .ptBR: "Botão deslizante contra erros com preenchimento",
            .en: "Anti-error sliding button with fill",
            .es: "Botón deslizante antierror con relleno"
        ],
        "micro.preset.32.title": [
            .ptBR: "Ações Extras da Barra de Ferramentas",
            .en: "Toolbar Overflow Actions",
            .es: "Acciones Extra de la Barra de Herramientas"
        ],
        "micro.preset.32.subtitle": [
            .ptBR: "Menu de reticências abre em cascata",
            .en: "Ellipsis menu opens in a cascade",
            .es: "El menú de puntos se abre en cascada"
        ],
        "micro.preset.33.title": [
            .ptBR: "Marcador de Brilho Esqueleto",
            .en: "Skeleton Shimmer Placeholder",
            .es: "Marcador de Brillo Esqueleto"
        ],
        "micro.preset.33.subtitle": [
            .ptBR: "Carregamento editorial com feixe luminoso",
            .en: "Editorial loading with a luminous beam",
            .es: "Carga editorial con haz luminoso"
        ],
        "micro.preset.34.title": [
            .ptBR: "Carregar Mais Itens",
            .en: "Load More Pagination",
            .es: "Cargar Más Elementos"
        ],
        "micro.preset.34.subtitle": [
            .ptBR: "Novos itens entram em cascata, o fim fica claro",
            .en: "New items cascade in, the end is clear",
            .es: "Los elementos nuevos entran en cascada, el fin es claro"
        ],
        "micro.preset.35.title": [
            .ptBR: "Disco Rotativo de Precisão",
            .en: "Precision Rotary Dial",
            .es: "Disco Giratorio de Precisión"
        ],
        "micro.preset.35.subtitle": [
            .ptBR: "Controle circular tátil com marcações de grau",
            .en: "Tactile circular control with degree markings",
            .es: "Control circular táctil con marcas de grado"
        ],
        "micro.preset.36.title": [
            .ptBR: "Disco de Velocidade FAB Radial",
            .en: "Radial FAB Speed Dial",
            .es: "Disco de Velocidad FAB Radial"
        ],
        "micro.preset.36.subtitle": [
            .ptBR: "Botão flutuante que expande ações em leque",
            .en: "Floating button that expands actions in a fan",
            .es: "Botón flotante que expande acciones en abanico"
        ],
        "micro.preset.37.title": [
            .ptBR: "Anel de Segurar para Confirmar",
            .en: "Hold-to-Confirm Ring",
            .es: "Anillo de Mantener para Confirmar"
        ],
        "micro.preset.37.subtitle": [
            .ptBR: "Pressão contínua com anel de progresso",
            .en: "Continuous press with a progress ring",
            .es: "Presión continua con anillo de progreso"
        ],
        "micro.preset.38.title": [
            .ptBR: "Acordeão de Pilha de Notificações",
            .en: "Notification Stack Accordion",
            .es: "Acordeón de Pila de Notificaciones"
        ],
        "micro.preset.38.subtitle": [
            .ptBR: "Pilha de alertas que expande em profundidade",
            .en: "Stack of alerts that expands in depth",
            .es: "Pila de alertas que se expande en profundidad"
        ],
        "micro.preset.39.title": [
            .ptBR: "Forma de Onda de Nota de Voz",
            .en: "Voice Note Waveform",
            .es: "Forma de Onda de Nota de Voz"
        ],
        "micro.preset.39.subtitle": [
            .ptBR: "Gravador de áudio com barras em tempo real",
            .en: "Audio recorder with real-time bars",
            .es: "Grabadora de audio con barras en tiempo real"
        ],
        "micro.preset.40.title": [
            .ptBR: "Uso de Armazenamento por Categoria",
            .en: "Storage Quota Segments",
            .es: "Uso de Almacenamiento por Categoría"
        ],
        "micro.preset.40.subtitle": [
            .ptBR: "Barra segmentada, toque para detalhar",
            .en: "Segmented bar, tap to inspect",
            .es: "Barra segmentada, toca para detallar"
        ],
        "micro.preset.41.title": [
            .ptBR: "Teclado PIN com Vibração e Desbloqueio",
            .en: "PIN Pad Shake & Unlock",
            .es: "Teclado PIN con Vibración y Desbloqueo"
        ],
        "micro.preset.41.subtitle": [
            .ptBR: "Validação de senha com vibração ou sucesso",
            .en: "Password validation with shake or success",
            .es: "Validación de contraseña con vibración o éxito"
        ],
        "micro.preset.42.title": [
            .ptBR: "Reações por Pressão Longa",
            .en: "Long Press Reaction Picker",
            .es: "Reacciones por Pulsación Larga"
        ],
        "micro.preset.42.subtitle": [
            .ptBR: "Segure para escolher a reação",
            .en: "Hold to pick a reaction",
            .es: "Mantén para elegir la reacción"
        ],
        "micro.preset.43.title": [
            .ptBR: "Botão de Download Transformável",
            .en: "Morphing Download Button",
            .es: "Botón de Descarga Transformable"
        ],
        "micro.preset.43.subtitle": [
            .ptBR: "Botão que vira círculo de progresso e marca de concluído",
            .en: "Button that becomes a progress circle and check",
            .es: "Botón que se convierte en círculo de progreso y marca de verificación"
        ],
        "micro.preset.44.title": [
            .ptBR: "Galeria de Fotos Deslizável",
            .en: "Photo Gallery Pager",
            .es: "Galería de Fotos Deslizable"
        ],
        "micro.preset.44.subtitle": [
            .ptBR: "Arraste entre fotos, toque duplo amplia",
            .en: "Drag between photos, double tap zooms",
            .es: "Arrastra entre fotos, doble toque amplía"
        ],
        "micro.preset.45.title": [
            .ptBR: "Pílula de Volume da Central de Controle",
            .en: "Control Center Volume Pill",
            .es: "Píldora de Volumen del Centro de Control"
        ],
        "micro.preset.45.subtitle": [
            .ptBR: "Deslizador vertical espesso que expande ao toque",
            .en: "Thick vertical slider that expands on touch",
            .es: "Deslizador vertical grueso con expansión al toque"
        ],
        "micro.preset.46.title": [
            .ptBR: "Seletor de Aparência",
            .en: "Appearance Picker Cards",
            .es: "Selector de Apariencia"
        ],
        "micro.preset.46.subtitle": [
            .ptBR: "Sistema, claro ou escuro com prévia real",
            .en: "System, light or dark with a real preview",
            .es: "Sistema, claro u oscuro con vista previa real"
        ],
        "micro.preset.47.title": [
            .ptBR: "Anel de Meta",
            .en: "Goal Progress Ring",
            .es: "Anillo de Meta"
        ],
        "micro.preset.47.subtitle": [
            .ptBR: "Some progresso: o anel e o percentual respondem",
            .en: "Add progress, ring and percent respond",
            .es: "Suma progreso, el anillo y el porcentaje responden"
        ],
        "micro.preset.48.title": [
            .ptBR: "Botão com Profundidade ao Pressionar",
            .en: "Pressable Depth Button",
            .es: "Botón con Profundidad al Pulsar"
        ],
        "micro.preset.48.subtitle": [
            .ptBR: "Pressionar afunda, soltar confirma",
            .en: "Pressing sinks it, releasing confirms",
            .es: "Al pulsar se hunde, al soltar confirma"
        ],
        "micro.preset.49.title": [
            .ptBR: "Segmentado Arrastável",
            .en: "Draggable Segmented Control",
            .es: "Segmentado Arrastrable"
        ],
        "micro.preset.49.subtitle": [
            .ptBR: "Arraste o polegar entre períodos",
            .en: "Drag the thumb between periods",
            .es: "Arrastra el pulgar entre períodos"
        ],
        "micro.preset.50.title": [
            .ptBR: "Texto Expansível",
            .en: "Expandable Read More Text",
            .es: "Texto Expandible"
        ],
        "micro.preset.50.subtitle": [
            .ptBR: "Expande no lugar, sem sair da lista",
            .en: "Expands in place, without leaving the list",
            .es: "Se expande en el lugar, sin salir de la lista"
        ],
        "micro.preset.51.title": [
            .ptBR: "Salvar com Confirmação",
            .en: "Bookmark Save Confirmation",
            .es: "Guardar con Confirmación"
        ],
        "micro.preset.51.subtitle": [
            .ptBR: "O marcador se preenche e confirma onde foi parar",
            .en: "Bookmark fills and confirms where it went",
            .es: "El marcador se llena y confirma dónde fue"
        ],
        "micro.preset.52.title": [
            .ptBR: "Copiar Código com Feedback",
            .en: "Copy Code Feedback",
            .es: "Copiar Código con Respuesta"
        ],
        "micro.preset.52.subtitle": [
            .ptBR: "Copia de verdade e confirma no botão",
            .en: "Copies for real and confirms in place",
            .es: "Copia de verdad y confirma en el botón"
        ],
        "micro.preset.53.title": [
            .ptBR: "Seletor de Dia da Semana",
            .en: "Week Day Strip Picker",
            .es: "Selector de Día de la Semana"
        ],
        "micro.preset.53.subtitle": [
            .ptBR: "Círculo de seleção viaja entre os dias",
            .en: "Selection circle travels between days",
            .es: "El círculo de selección viaja entre los días"
        ],
        "micro.preset.54.title": [
            .ptBR: "Paywall com Desfoque Revelado",
            .en: "Paywall Blur Reveal",
            .es: "Muro de Pago con Desenfoque Revelado"
        ],
        "micro.preset.54.subtitle": [
            .ptBR: "Conteúdo borrado, planos claros, o desbloqueio é animado",
            .en: "Blurred content, clear plans, unlock animates",
            .es: "Contenido borroso, planes claros, el desbloqueo se anima"
        ],
        "micro.preset.55.title": [
            .ptBR: "Cartão de Geometria Correspondente Hero",
            .en: "Hero Matched Geometry Card",
            .es: "Tarjeta de Geometría Correspondiente Hero"
        ],
        "micro.preset.55.subtitle": [
            .ptBR: "Expansão espacial contínua de miniatura para tela cheia",
            .en: "Continuous spatial expansion from thumbnail to full screen",
            .es: "Expansión espacial continua de miniatura a pantalla completa"
        ],
        "animations.preset.63.title": [
            .ptBR: "Shader de Fluxo Aurora",
            .en: "Aurora Flow Shader",
            .es: "Shader de Flujo Aurora"
        ],
        "animations.preset.63.subtitle": [
            .ptBR: "Gradiente vivo gerado na GPU a partir da paleta",
            .en: "Living gradient generated on the GPU from the palette",
            .es: "Degradado vivo generado en la GPU desde la paleta"
        ],
        "animations.preset.64.title": [
            .ptBR: "Shader de Brilho Holográfico",
            .en: "Holographic Sheen Shader",
            .es: "Shader de Brillo Holográfico"
        ],
        "animations.preset.64.subtitle": [
            .ptBR: "Brilho holográfico varrendo a superfície",
            .en: "Holographic sheen sweeping the surface",
            .es: "Brillo holográfico barriendo la superficie"
        ],
        "animations.preset.65.title": [
            .ptBR: "Luz na Superfície da Água",
            .en: "Water Surface Light",
            .es: "Luz en la Superficie del Agua"
        ],
        "animations.preset.65.subtitle": [
            .ptBR: "Rede de luz refratada sobre água calma gerada na GPU",
            .en: "Refracted light web over calm water generated on the GPU",
            .es: "Red de luz refractada sobre agua calma generada en la GPU"
        ],
        "animations.preset.66.title": [
            .ptBR: "Grade Elástica Deformada",
            .en: "Spring Grid Warp",
            .es: "Cuadrícula Elástica Deformada"
        ],
        "animations.preset.66.subtitle": [
            .ptBR: "Grade de linhas deformada por um foco que órbita devagar",
            .en: "Line grid warped by a slowly orbiting focus",
            .es: "Cuadrícula de líneas deformada por un foco que órbita despacio"
        ],
        "animations.preset.67.title": [
            .ptBR: "Iridescência de Filme Fino",
            .en: "Thin Film Iridescence",
            .es: "Iridescencia de Película Fina"
        ],
        "animations.preset.67.subtitle": [
            .ptBR: "Bandas de interferência de filme fino como bolha de sabão calma",
            .en: "Thin film interference bands like a calm soap bubble",
            .es: "Bandas de interferencia de película fina como burbuja de jabón tranquila"
        ],
        "animations.preset.68.title": [
            .ptBR: "Vagalumes em Canvas",
            .en: "Canvas Fireflies",
            .es: "Luciérnagas en Canvas"
        ],
        "animations.preset.68.subtitle": [
            .ptBR: "Vagalumes ambientes com brilho pulsante",
            .en: "Ambient fireflies with pulsing glow",
            .es: "Luciérnagas ambientales con brillo pulsante"
        ],
        "animations.preset.69.title": [
            .ptBR: "Neve em Canvas",
            .en: "Canvas Snowfall",
            .es: "Nevada en Canvas"
        ],
        "animations.preset.69.subtitle": [
            .ptBR: "Neve contínua com balanço lateral",
            .en: "Continuous snowfall with lateral sway",
            .es: "Nevada continua con balanceo lateral"
        ],
        "animations.preset.70.title": [
            .ptBR: "Explosão de Faíscas",
            .en: "Spark Burst Celebration",
            .es: "Explosión de Chispas"
        ],
        "animations.preset.70.subtitle": [
            .ptBR: "Faíscas radiais com gravidade em ciclos contidos de celebração",
            .en: "Radial sparks with gravity in contained celebration cycles",
            .es: "Chispas radiales con gravedad en ciclos contenidos"
        ],
        "animations.preset.71.title": [
            .ptBR: "Trilhas de Campo de Fluxo",
            .en: "Flow Field Trails",
            .es: "Estelas de Campo de Flujo"
        ],
        "animations.preset.71.subtitle": [
            .ptBR: "Campo generativo com trilhas de movimento",
            .en: "Generative field with motion trails",
            .es: "Campo generativo con estelas de movimiento"
        ],
        "animations.preset.72.title": [
            .ptBR: "Enxame do Cursor",
            .en: "Cursor Swarm",
            .es: "Enjambre del Cursor"
        ],
        "animations.preset.72.subtitle": [
            .ptBR: "Enxame de partículas atraído pelo cursor",
            .en: "Particle swarm attracted to the cursor",
            .es: "Enjambre de partículas atraído por el cursor"
        ],
        "animations.preset.73.title": [
            .ptBR: "Azulejos de Arcos Truchet",
            .en: "Truchet Arc Tiles",
            .es: "Azulejos de Arcos Truchet"
        ],
        "animations.preset.73.subtitle": [
            .ptBR: "Arcos de quarto de círculo em grade que se conectam em caminhos contínuos",
            .en: "Quarter-circle arcs on a grid connecting into continuous paths",
            .es: "Arcos de cuarto de círculo en cuadrícula que se conectan en caminos continuos"
        ],
        "animations.preset.74.title": [
            .ptBR: "Construção da Espiral de Fibonacci",
            .en: "Fibonacci Spiral Construction",
            .es: "Construcción de la Espiral de Fibonacci"
        ],
        "animations.preset.74.subtitle": [
            .ptBR: "Quadrados de Fibonacci com a espiral áurea desenhada por uma cabeça luminosa",
            .en: "Fibonacci squares with the golden spiral drawn by a glowing head",
            .es: "Cuadrados de Fibonacci con la espiral áurea dibujada por una cabeza luminosa"
        ],
        "animations.preset.75.title": [
            .ptBR: "Pulsos em Trilhas de Circuito",
            .en: "Circuit Trace Pulses",
            .es: "Pulsos en Pistas de Circuito"
        ],
        "animations.preset.75.subtitle": [
            .ptBR: "Trilhas ortogonais de placa com vias e pulsos dobrando as esquinas",
            .en: "Orthogonal board traces with vias and pulses turning the corners",
            .es: "Pistas ortogonales de placa con vías y pulsos girando en las esquinas"
        ],
        "animations.preset.76.title": [
            .ptBR: "Bandas de Fluxo Sankey",
            .en: "Sankey Flow Bands",
            .es: "Bandas de Flujo Sankey"
        ],
        "animations.preset.76.subtitle": [
            .ptBR: "Um fluxo que se divide em bandas proporcionais para quatro destinos",
            .en: "One flow splitting into proportional bands toward four destinations",
            .es: "Un flujo que se divide en bandas proporcionales hacia cuatro destinos"
        ],
        "animations.preset.77.title": [
            .ptBR: "Padrões de Placa de Chladni",
            .en: "Chladni Plate Patterns",
            .es: "Patrones de Placa de Chladni"
        ],
        "animations.preset.77.subtitle": [
            .ptBR: "Areia acumulada nas linhas nodais de uma placa vibrando, modos que evoluem",
            .en: "Sand gathered on the nodal lines of a vibrating plate, modes evolving",
            .es: "Arena acumulada en las líneas nodales de una placa vibrante, modos que evolucionan"
        ],
        "animations.preset.78.title": [
            .ptBR: "Curva de Engrenagem Hipotrocoide",
            .en: "Hypotrochoid Gear Curve",
            .es: "Curva de Engranaje Hipotrocoide"
        ],
        "animations.preset.78.subtitle": [
            .ptBR: "Caneta numa engrenagem rolando dentro de um anel, traço completo e rastro",
            .en: "A pen in a gear rolling inside a ring, full trace with a bright trail",
            .es: "Una pluma en un engranaje rodando dentro de un anillo, trazo completo y estela"
        ],
        "animations.preset.79.title": [
            .ptBR: "Gráfico de Arcos Sunburst",
            .en: "Sunburst Arc Chart",
            .es: "Gráfico de Arcos Sunburst"
        ],
        "animations.preset.79.subtitle": [
            .ptBR: "Anéis concêntricos de segmentos proporcionais girando em sentidos opostos",
            .en: "Concentric rings of proportional segments turning in opposite directions",
            .es: "Anillos concéntricos de segmentos proporcionales girando en sentidos opuestos"
        ],
        "animations.preset.80.title": [
            .ptBR: "Grade de Quarteirões com Tráfego",
            .en: "City Block Traffic Grid",
            .es: "Cuadrícula de Manzanas con Tráfico"
        ],
        "animations.preset.80.subtitle": [
            .ptBR: "Quarteirões, avenidas e carros fluindo nas duas direções da grade urbana",
            .en: "City blocks, avenues and cars flowing both ways on the urban grid",
            .es: "Manzanas, avenidas y coches fluyendo en ambos sentidos de la cuadrícula urbana"
        ],
        "animations.preset.81.title": [
            .ptBR: "Linhas de Transporte Urbano",
            .en: "Transit Route Lines",
            .es: "Líneas de Transporte Urbano"
        ],
        "animations.preset.81.subtitle": [
            .ptBR: "Rotas coloridas com estações e trens viajando entre paradas",
            .en: "Colored routes with stations and trains traveling between stops",
            .es: "Rutas de colores con estaciones y trenes viajando entre paradas"
        ],
        "animations.preset.82.title": [
            .ptBR: "Feixe de Farol Girando",
            .en: "Lighthouse Beam Sweep",
            .es: "Haz de Faro Girando"
        ],
        "animations.preset.82.subtitle": [
            .ptBR: "Farol listrado sobre o mar com feixe duplo varrendo a noite devagar",
            .en: "Striped lighthouse over the sea with a double beam sweeping the night slowly",
            .es: "Faro a rayas sobre el mar con haz doble barriendo la noche despacio"
        ],
        "animations.preset.83.title": [
            .ptBR: "Ciclo de Fases da Lua",
            .en: "Moon Phase Cycle",
            .es: "Ciclo de Fases de la Luna"
        ],
        "animations.preset.83.subtitle": [
            .ptBR: "Terminador real da lua atravessando o disco em ciclo calmo de fases",
            .en: "The real lunar terminator crossing the disc in a calm phase cycle",
            .es: "El terminador lunar real cruzando el disco en un ciclo tranquilo de fases"
        ],
        "animations.preset.84.title": [
            .ptBR: "Órbitas Planetárias de Planetário",
            .en: "Orrery Planet Orbits",
            .es: "Órbitas Planetarias de Planetario"
        ],
        "animations.preset.84.subtitle": [
            .ptBR: "Cinco planetas em órbitas elípticas com velocidade menor quanto mais longe",
            .en: "Five planets on elliptical orbits, slower the farther they are",
            .es: "Cinco planetas en órbitas elípticas, más lentos cuanto más lejos"
        ],
        "animations.preset.85.title": [
            .ptBR: "Espectrograma em Cascata",
            .en: "Spectrogram Waterfall",
            .es: "Espectrograma en Cascada"
        ],
        "animations.preset.85.subtitle": [
            .ptBR: "Mapa de calor de frequências rolando, com harmônicos que sobem e descem",
            .en: "A scrolling frequency heat map with harmonics rising and falling",
            .es: "Mapa de calor de frecuencias desplazándose, con armónicos que suben y bajan"
        ],
        "animations.preset.86.title": [
            .ptBR: "Grade de Atividade do Ano",
            .en: "Activity Heatmap Grid",
            .es: "Cuadrícula de Actividad del Año"
        ],
        "animations.preset.86.subtitle": [
            .ptBR: "Semanas e dias em quadrados arredondados com uma varredura de destaque",
            .en: "Weeks and days in rounded squares with a highlight sweep",
            .es: "Semanas y días en cuadrados redondeados con un barrido de resaltado"
        ],
        "animations.preset.87.title": [
            .ptBR: "Candles de Mercado em Deriva",
            .en: "Candlestick Market Drift",
            .es: "Velas de Mercado a la Deriva"
        ],
        "animations.preset.87.subtitle": [
            .ptBR: "Velas de abertura e fechamento rolando com linha de tendência",
            .en: "Open and close candles scrolling with a trend line",
            .es: "Velas de apertura y cierre desplazándose con línea de tendencia"
        ],
        "animations.preset.88.title": [
            .ptBR: "Campo de Clusters Gaussianos",
            .en: "Gaussian Cluster Field",
            .es: "Campo de Clústeres Gaussianos"
        ],
        "animations.preset.88.subtitle": [
            .ptBR: "Quatro nuvens de pontos gaussianas respirando sobre eixos discretos",
            .en: "Four Gaussian point clouds breathing over quiet axes",
            .es: "Cuatro nubes de puntos gaussianas respirando sobre ejes discretos"
        ],
        "animations.preset.89.title": [
            .ptBR: "Distribuição em Curva de Sino",
            .en: "Bell Curve Distribution",
            .es: "Distribución en Curva de Campana"
        ],
        "animations.preset.89.subtitle": [
            .ptBR: "Três gaussianas preenchidas com médias e larguras que derivam devagar",
            .en: "Three filled Gaussians with means and widths drifting slowly",
            .es: "Tres gaussianas rellenas con medias y anchos derivando despacio"
        ],
        "animations.preset.90.title": [
            .ptBR: "Ativações em Camadas Neurais",
            .en: "Neural Layer Activations",
            .es: "Activaciones en Capas Neuronales"
        ],
        "animations.preset.90.subtitle": [
            .ptBR: "Camadas de neurônios com uma onda de ativação atravessando a rede",
            .en: "Neuron layers with an activation wave crossing the network",
            .es: "Capas de neuronas con una onda de activación cruzando la red"
        ],
        "animations.preset.91.title": [
            .ptBR: "Cristal de Floco de Neve",
            .en: "Snowflake Crystal Growth",
            .es: "Cristal de Copo de Nieve"
        ],
        "animations.preset.91.subtitle": [
            .ptBR: "Seis braços dendríticos crescendo e recolhendo em ciclo de cristalização",
            .en: "Six dendritic arms growing and receding in a crystallization cycle",
            .es: "Seis brazos dendríticos creciendo y retrocediendo en ciclo de cristalización"
        ],
        "animations.preset.92.title": [
            .ptBR: "Descarga de Raio Ramificado",
            .en: "Lightning Branch Discharge",
            .es: "Descarga de Rayo Ramificado"
        ],
        "animations.preset.92.subtitle": [
            .ptBR: "Raio principal com ramificações e clarão que decai a cada descarga",
            .en: "A main bolt with branches and a flash decaying after each strike",
            .es: "Rayo principal con ramificaciones y destello que decae tras cada descarga"
        ],
        "animations.preset.93.title": [
            .ptBR: "Onda do Mar Enrolando",
            .en: "Curling Ocean Wave",
            .es: "Ola del Mar Enrollándose"
        ],
        "animations.preset.93.subtitle": [
            .ptBR: "Crista grande que enrola sobre si mesma com espuma na borda e borrifos",
            .en: "A large crest curling over itself with foam on the lip and spray",
            .es: "Una cresta grande enrollándose sobre sí misma con espuma en el borde y rocío"
        ],
        "animations.preset.94.title": [
            .ptBR: "Cristas de Dunas do Deserto",
            .en: "Desert Dune Ridges",
            .es: "Crestas de Dunas del Desierto"
        ],
        "animations.preset.94.subtitle": [
            .ptBR: "Dunas suaves com face de sombra, crista iluminada e vento soprando areia",
            .en: "Smooth dunes with a shadow face, lit crest and wind-blown sand",
            .es: "Dunas suaves con cara de sombra, cresta iluminada y viento soplando arena"
        ],
        "animations.preset.95.title": [
            .ptBR: "Bosque de Bambu Balançando",
            .en: "Bamboo Grove Sway",
            .es: "Bosque de Bambú Balanceándose"
        ],
        "animations.preset.95.subtitle": [
            .ptBR: "Colmos segmentados com nós e folhas que balançam em ventos diferentes",
            .en: "Segmented culms with nodes and leaves swaying in different winds",
            .es: "Tallos segmentados con nudos y hojas balanceándose con vientos distintos"
        ],
        "animations.preset.96.title": [
            .ptBR: "Pétalas de Cerejeira",
            .en: "Cherry Blossom Petals",
            .es: "Pétalos de Cerezo"
        ],
        "animations.preset.96.subtitle": [
            .ptBR: "Pétalas com entalhe tombando e girando enquanto caem devagar",
            .en: "Notched petals tumbling and turning as they fall slowly",
            .es: "Pétalos con muesca volteando y girando mientras caen despacio"
        ],
        "animations.preset.97.title": [
            .ptBR: "Voo de Avião de Papel",
            .en: "Paper Plane Flight Path",
            .es: "Vuelo de Avión de Papel"
        ],
        "animations.preset.97.subtitle": [
            .ptBR: "Avião de papel fazendo uma volta numa rota tracejada entre nuvens",
            .en: "A paper plane looping along a dashed route between clouds",
            .es: "Un avión de papel haciendo un rizo en una ruta punteada entre nubes"
        ],
        "animations.preset.98.title": [
            .ptBR: "Balões Subindo Devagar",
            .en: "Hot Air Balloons Rise",
            .es: "Globos Subiendo Despacio"
        ],
        "animations.preset.98.subtitle": [
            .ptBR: "Balões listrados com cestos subindo em profundidades diferentes",
            .en: "Striped balloons with baskets rising at different depths",
            .es: "Globos a rayas con cestas subiendo a distintas profundidades"
        ],
        "animations.preset.99.title": [
            .ptBR: "Passagem de Satélite em Órbita",
            .en: "Satellite Orbit Pass",
            .es: "Paso de Satélite en Órbita"
        ],
        "animations.preset.99.subtitle": [
            .ptBR: "Satélite com painéis cruzando sobre o arco do planeta e sinal pulsante",
            .en: "A satellite with panels crossing over the planet arc with a pulsing signal",
            .es: "Un satélite con paneles cruzando sobre el arco del planeta con señal pulsante"
        ],
        "animations.preset.100.title": [
            .ptBR: "Linha do Tempo de Marcos",
            .en: "Milestone Timeline Path",
            .es: "Línea de Tiempo de Hitos"
        ],
        "animations.preset.100.subtitle": [
            .ptBR: "Jornada com cinco marcos, progresso preenchendo e marca ao concluir cada um",
            .en: "A journey with five milestones, progress filling and a check as each completes",
            .es: "Un recorrido con cinco hitos, progreso llenándose y marca al completar cada uno"
        ],
        "micro.preset.56.title": [
            .ptBR: "Sequência de Sucesso",
            .en: "Success Sequence",
            .es: "Secuencia de Éxito"
        ],
        "micro.preset.56.subtitle": [
            .ptBR: "Botão vira marca de concluído em três tempos com PhaseAnimator",
            .en: "Button becomes a check in three beats with PhaseAnimator",
            .es: "El botón se convierte en marca de verificación en tres tiempos con PhaseAnimator"
        ],
        "micro.preset.57.title": [
            .ptBR: "Temporizador de Foco",
            .en: "Focus Timer Ring",
            .es: "Temporizador de Enfoque"
        ],
        "micro.preset.57.subtitle": [
            .ptBR: "Iniciar, pausar e retomar com anel ao vivo",
            .en: "Start, pause and resume with a live ring",
            .es: "Iniciar, pausar y reanudar con anillo en vivo"
        ],
        "micro.preset.58.title": [
            .ptBR: "Tremida de Erro",
            .en: "Error Shake",
            .es: "Sacudida de Error"
        ],
        "micro.preset.58.subtitle": [
            .ptBR: "Tremida de erro com retorno elástico por fases",
            .en: "Error shake with elastic return across phases",
            .es: "Sacudida de error con retorno elástico por fases"
        ],
        "micro.preset.59.title": [
            .ptBR: "Banner de Conquista",
            .en: "Achievement Banner",
            .es: "Banner de Logro"
        ],
        "micro.preset.59.subtitle": [
            .ptBR: "Cai do topo, expande ao toque, some sozinho",
            .en: "Drops from the top, expands on tap, dismisses itself",
            .es: "Cae desde arriba, se expande al tocar, se cierra solo"
        ],
        "micro.preset.60.title": [
            .ptBR: "Cartão com Arrasto Elástico",
            .en: "Rubber Band Drag Card",
            .es: "Tarjeta con Arrastre Elástico"
        ],
        "micro.preset.60.subtitle": [
            .ptBR: "Resistência cresce, soltar volta com mola",
            .en: "Resistance grows, release springs back",
            .es: "La resistencia crece, al soltar vuelve con resorte"
        ],
        "micro.preset.61.title": [
            .ptBR: "Entrada de Cartão Distribuído",
            .en: "Card Deal Entrance",
            .es: "Entrada de Tarjeta Repartida"
        ],
        "micro.preset.61.subtitle": [
            .ptBR: "Cartão entra girando e assenta com overshoot",
            .en: "Card deals in spinning and settles with overshoot",
            .es: "La tarjeta entra girando y se asienta con overshoot"
        ],
        "micro.preset.62.title": [
            .ptBR: "Explosão de Confetes",
            .en: "Confetti Burst",
            .es: "Explosión de Confeti"
        ],
        "micro.preset.62.subtitle": [
            .ptBR: "Explosão de confetes com gravidade e esvoaço ao toque",
            .en: "Confetti burst with gravity and flutter on tap",
            .es: "Explosión de confeti con gravedad y aleteo al tocar"
        ],
        "micro.preset.63.title": [
            .ptBR: "Dissolução em Ruído",
            .en: "Noise Dissolve",
            .es: "Disolución en Ruido"
        ],
        "micro.preset.63.subtitle": [
            .ptBR: "Transição que dissolve em ruído com borda luminosa",
            .en: "Transition that dissolves into noise with a glowing edge",
            .es: "Transición que se disuelve en ruido con borde luminoso"
        ],
        "micro.preset.64.title": [
            .ptBR: "Sino que Salta",
            .en: "Bell Bounce",
            .es: "Campana que Salta"
        ],
        "micro.preset.64.subtitle": [
            .ptBR: "Sino salta a cada notificação nova",
            .en: "Bell bounces on every new notification",
            .es: "La campana salta con cada notificación nueva"
        ],
        "micro.preset.65.title": [
            .ptBR: "Indicador de Digitação",
            .en: "Chat Typing Indicator",
            .es: "Indicador de Escritura"
        ],
        "micro.preset.65.subtitle": [
            .ptBR: "Pontos enquanto digita, mensagem ao chegar",
            .en: "Dots while typing, message on arrival",
            .es: "Puntos mientras escribe, mensaje al llegar"
        ],
        "micro.preset.66.title": [
            .ptBR: "Wi-Fi com Cor Variável",
            .en: "Wi-Fi Variable Color",
            .es: "Wi-Fi con Color Variable"
        ],
        "micro.preset.66.subtitle": [
            .ptBR: "Camadas acendem em sequência como sinal buscando rede",
            .en: "Layers light up in sequence like a signal searching for a network",
            .es: "Las capas se encienden en secuencia como una señal buscando red"
        ],
        "micro.preset.67.title": [
            .ptBR: "Troca Reproduzir/Pausar",
            .en: "Play Pause Replace",
            .es: "Intercambio Reproducir/Pausar"
        ],
        "micro.preset.67.subtitle": [
            .ptBR: "Troca de símbolo com transformação animada",
            .en: "Symbol swap with an animated morph",
            .es: "Intercambio de símbolo con transformación animada"
        ],
        "micro.preset.68.title": [
            .ptBR: "Toque Duplo para Curtir",
            .en: "Double Tap to Like Photo",
            .es: "Doble Toque para Dar Me Gusta"
        ],
        "micro.preset.68.subtitle": [
            .ptBR: "Coração nasce onde o dedo tocou",
            .en: "Heart is born where the finger tapped",
            .es: "El corazón nace donde tocó el dedo"
        ],
        "micro.preset.69.title": [
            .ptBR: "Medidor de Valor Variável",
            .en: "Variable Value Gauge",
            .es: "Medidor de Valor Variable"
        ],
        "micro.preset.69.subtitle": [
            .ptBR: "Preenchimento do símbolo dirigido por valor contínuo",
            .en: "Symbol fill driven by a continuous value",
            .es: "Relleno del símbolo dirigido por un valor continuo"
        ],
        "micro.preset.70.title": [
            .ptBR: "Cartão Prévio de Permissão",
            .en: "Permission Primer Card",
            .es: "Tarjeta Previa de Permiso"
        ],
        "micro.preset.70.subtitle": [
            .ptBR: "Explica antes de pedir, respeita o não",
            .en: "Explains before asking, respects no",
            .es: "Explica antes de pedir, respeta el no"
        ],
        "micro.preset.71.title": [
            .ptBR: "Botão que se Inclina para o Ponteiro",
            .en: "Button Leaning Toward the Pointer",
            .es: "Botón Inclinándose hacia el Puntero"
        ],
        "micro.preset.71.subtitle": [
            .ptBR: "Botão segue o ponteiro com parallax e volta com mola",
            .en: "Button follows the pointer with parallax and springs back",
            .es: "El botón sigue al puntero con parallax y vuelve con resorte"
        ],
        "micro.preset.72.title": [
            .ptBR: "Barra Inferior que Estica entre Abas",
            .en: "Bottom Bar Stretching Between Tabs",
            .es: "Barra Inferior Estirándose entre Pestañas"
        ],
        "micro.preset.72.subtitle": [
            .ptBR: "Pílula ativa estica com bordas em molas diferentes",
            .en: "Active pill stretches with edges on different springs",
            .es: "La píldora activa se estira con bordes en resortes distintos"
        ],
        "micro.preset.73.title": [
            .ptBR: "Dica que Desliza entre Botões",
            .en: "Tooltip Gliding Between Triggers",
            .es: "Ayuda Deslizándose entre Botones"
        ],
        "micro.preset.73.subtitle": [
            .ptBR: "Uma superfície só desliza e troca o texto em fusão cruzada",
            .en: "One surface glides and crossfades its text",
            .es: "Una sola superficie se desliza y cambia el texto con fundido"
        ],
        "micro.preset.74.title": [
            .ptBR: "Controle que Achata com a Velocidade",
            .en: "Slider Squashing With Velocity",
            .es: "Control Aplastándose con la Velocidad"
        ],
        "micro.preset.74.subtitle": [
            .ptBR: "Botão achata conforme a velocidade do arrasto",
            .en: "Knob squashes with drag velocity",
            .es: "El botón se aplasta según la velocidad del arrastre"
        ],
        "micro.preset.75.title": [
            .ptBR: "Cordinha Virando o Tema",
            .en: "Pull Cord Toggling the Theme",
            .es: "Cordón que Cambia el Tema"
        ],
        "micro.preset.75.subtitle": [
            .ptBR: "Puxe a cordinha, solte e o tema vira com balanço",
            .en: "Pull the cord, release, and the theme flips with a swing",
            .es: "Tira del cordón, suelta y el tema cambia con balanceo"
        ],
        "micro.preset.76.title": [
            .ptBR: "Menções que Sobem do Cursor",
            .en: "Mention List Rising From the Caret",
            .es: "Menciones Subiendo desde el Cursor"
        ],
        "micro.preset.76.subtitle": [
            .ptBR: "Sugestões sobem em cascata a partir do campo",
            .en: "Suggestions rise in cascade from the field",
            .es: "Las sugerencias suben en cascada desde el campo"
        ],
        "micro.preset.77.title": [
            .ptBR: "Anel de Caracteres até o Limite",
            .en: "Character Ring Filling to the Limit",
            .es: "Anillo de Caracteres hasta el Límite"
        ],
        "micro.preset.77.subtitle": [
            .ptBR: "O anel enche, muda de cor e treme ao estourar",
            .en: "Ring fills, shifts color, and shakes past the limit",
            .es: "El anillo se llena, cambia de color y tiembla al pasarse"
        ],
        "micro.preset.78.title": [
            .ptBR: "Preço que Rola entre Planos",
            .en: "Price Rolling Between Plans",
            .es: "Precio que Rueda entre Planes"
        ],
        "micro.preset.78.subtitle": [
            .ptBR: "Preço rola como odômetro ao trocar o período",
            .en: "Price rolls like an odometer when the period changes",
            .es: "El precio rueda como odómetro al cambiar el período"
        ],
        "micro.preset.79.title": [
            .ptBR: "Lista que Estica para Atualizar",
            .en: "List Stretching Down to Refresh",
            .es: "Lista Estirándose para Actualizar"
        ],
        "micro.preset.79.subtitle": [
            .ptBR: "Puxe, o anel enche e itens novos entram em cascata",
            .en: "Pull, the ring fills, and fresh items cascade in",
            .es: "Tira, el anillo se llena y los ítems nuevos entran en cascada"
        ],
        "micro.preset.80.title": [
            .ptBR: "Moldura de Recorte que Redimensiona a Foto",
            .en: "Crop Frame Corners Resizing the Photo",
            .es: "Marco de Recorte que Redimensiona la Foto"
        ],
        "micro.preset.80.subtitle": [
            .ptBR: "Arraste os cantos, grade de terços e proporção ao toque",
            .en: "Drag the corners, thirds grid, tap for aspect ratio",
            .es: "Arrastra las esquinas, cuadrícula de tercios y proporción al tocar"
        ],
        "micro.preset.81.title": [
            .ptBR: "Valor Deslizando até um Alvo Móvel sem Quina",
            .en: "Value Gliding to a Moving Target Without a Kink",
            .es: "Valor Deslizándose hacia un Objetivo Móvil sin Quiebre"
        ],
        "micro.preset.81.subtitle": [
            .ptBR: "Alvo muda no meio do caminho e o valor herda a velocidade, sem tranco",
            .en: "Retarget mid-flight: position and velocity carry over, no kink",
            .es: "Cambia el objetivo a mitad de camino: hereda posición y velocidad, sin tirón"
        ],
        "micro.preset.82.title": [
            .ptBR: "Ícone de Menu que Vira Fechar por Segmentos",
            .en: "Menu Icon Morphing by Segments",
            .es: "Ícono de Menú que se Vuelve Cerrar por Segmentos"
        ],
        "micro.preset.82.subtitle": [
            .ptBR: "Arraste para transformar o ícone, solte e ele assenta no estado mais perto",
            .en: "Drag to morph the icon, release and it settles to the nearest state",
            .es: "Arrastra para transformar el ícono, suelta y se asienta en el estado más cercano"
        ],
        "micro.preset.83.title": [
            .ptBR: "Cometa Orbitando a Borda do Cartão",
            .en: "Comet Trail Orbiting the Card Border",
            .es: "Cometa Orbitando el Borde de la Tarjeta"
        ],
        "micro.preset.83.subtitle": [
            .ptBR: "Janela de traço deslizante com cabeça brilhante e cauda que apaga",
            .en: "A sliding stroke window with a bright head and a fading tail",
            .es: "Ventana de trazo deslizante con cabeza brillante y cola que se apaga"
        ],
        "micro.preset.84.title": [
            .ptBR: "Pílula de Pensamento com Etapas Expansíveis",
            .en: "Thinking Pill With Expandable Steps",
            .es: "Píldora de Pensamiento con Etapas Expandibles"
        ],
        "micro.preset.84.subtitle": [
            .ptBR: "Status que brilha, etapas ao vivo e conclusão com tempo",
            .en: "Shimmering status, live steps, and a timed completion",
            .es: "Estado que brilla, etapas en vivo y conclusión con tiempo"
        ],
        "micro.preset.85.title": [
            .ptBR: "Barra de Vídeo com Capítulos que Encaixam",
            .en: "Chapter Seek Bar With Magnetic Snap",
            .es: "Barra de Video con Capítulos que Encajan"
        ],
        "micro.preset.85.subtitle": [
            .ptBR: "Arraste para buscar: os capítulos atraem o dedo e mostram prévia",
            .en: "Drag to seek: chapters attract your finger and show a preview",
            .es: "Arrastra para buscar: los capítulos atraen el dedo y muestran vista previa"
        ],
        "transitions.reduce_motion": [
            .ptBR: "Reduzir movimento",
            .en: "Reduce motion",
            .es: "Reducir movimiento"
        ],
        "demo.a11y.card_deal": [
            .ptBR: "Reproduzir entrada do cartão",
            .en: "Play card entrance",
            .es: "Reproducir entrada de la tarjeta"
        ],
        "demo.a11y.success": [
            .ptBR: "Reproduzir sequência de sucesso",
            .en: "Play success sequence",
            .es: "Reproducir secuencia de éxito"
        ],
        "demo.a11y.confetti": [
            .ptBR: "Toque para explodir confetes",
            .en: "Tap to burst confetti",
            .es: "Toca para explotar confeti"
        ],
        "demo.a11y.fireflies": [
            .ptBR: "Vagalumes ambientes",
            .en: "Ambient fireflies",
            .es: "Luciérnagas ambientales"
        ],
        "demo.a11y.flow_field": [
            .ptBR: "Campo de fluxo generativo",
            .en: "Generative flow field",
            .es: "Campo de flujo generativo"
        ],
        "demo.a11y.magnetic": [
            .ptBR: "Enxame atraído pelo cursor",
            .en: "Swarm attracted to the cursor",
            .es: "Enjambre atraído por el cursor"
        ],
        "demo.a11y.snowfall": [
            .ptBR: "Neve caindo",
            .en: "Falling snow",
            .es: "Nieve cayendo"
        ],
        "demo.a11y.aurora": [
            .ptBR: "Aurora animada gerada por shader",
            .en: "Animated aurora generated by a shader",
            .es: "Aurora animada generada por shader"
        ],
        "demo.a11y.holographic": [
            .ptBR: "Cartão com brilho holográfico",
            .en: "Card with holographic sheen",
            .es: "Tarjeta con brillo holográfico"
        ],
        "demo.a11y.noise_dissolve": [
            .ptBR: "Toque para dissolver e restaurar",
            .en: "Tap to dissolve and restore",
            .es: "Toca para disolver y restaurar"
        ],
        "demo.a11y.bell": [
            .ptBR: "Simular nova notificação",
            .en: "Simulate new notification",
            .es: "Simular nueva notificación"
        ],
        "demo.a11y.gauge": [
            .ptBR: "Nível do símbolo variável",
            .en: "Variable symbol level",
            .es: "Nivel del símbolo variable"
        ],
        "demo.error.code": [
            .ptBR: "Código",
            .en: "Code",
            .es: "Código"
        ],
        "demo.error.validate": [
            .ptBR: "Validar",
            .en: "Validate",
            .es: "Validar"
        ],
        "demo.confetti.tap": [
            .ptBR: "Toque para celebrar",
            .en: "Tap to celebrate",
            .es: "Toca para celebrar"
        ],
        "micro.a11y.achievement": [
            .ptBR: "Conquista desbloqueada, sequência de sete dias",
            .en: "Achievement unlocked, seven-day streak",
            .es: "Logro desbloqueado, racha de siete días"
        ],
        "micro.a11y.add_steps": [
            .ptBR: "Adicionar 500 passos",
            .en: "Add 500 steps",
            .es: "Añadir 500 pasos"
        ],
        "micro.a11y.typing": [
            .ptBR: "Ana está digitando",
            .en: "Ana is typing",
            .es: "Ana está escribiendo"
        ],
        "micro.a11y.apply_coupon": [
            .ptBR: "Aplicar cupom",
            .en: "Apply coupon",
            .es: "Aplicar cupón"
        ],
        "micro.a11y.archive_item": [
            .ptBR: "Arquivar %@",
            .en: "Archive %@",
            .es: "Archivar %@"
        ],
        "micro.a11y.clear_filters": [
            .ptBR: "Limpar todos os filtros",
            .en: "Clear all filters",
            .es: "Borrar todos los filtros"
        ],
        "micro.a11y.clear_command": [
            .ptBR: "Limpar busca de comandos",
            .en: "Clear command search",
            .es: "Borrar búsqueda de comandos"
        ],
        "micro.a11y.clear_search": [
            .ptBR: "Limpar busca",
            .en: "Clear search",
            .es: "Borrar búsqueda"
        ],
        "micro.a11y.complete_lesson": [
            .ptBR: "Concluir lição",
            .en: "Complete lesson",
            .es: "Completar lección"
        ],
        "micro.a11y.delete_item": [
            .ptBR: "Excluir %@",
            .en: "Delete %@",
            .es: "Eliminar %@"
        ],
        "micro.a11y.dismiss_achievement": [
            .ptBR: "Dispensar conquista",
            .en: "Dismiss achievement",
            .es: "Descartar logro"
        ],
        "micro.a11y.drag_hint": [
            .ptBR: "Arraste em qualquer direção, ele volta ao soltar",
            .en: "Drag in any direction, it springs back on release",
            .es: "Arrastra en cualquier dirección, vuelve al soltar"
        ],
        "micro.a11y.draggable": [
            .ptBR: "Cartão arrastável",
            .en: "Draggable card",
            .es: "Tarjeta arrastrable"
        ],
        "micro.a11y.focus_timer": [
            .ptBR: "Temporizador de foco",
            .en: "Focus timer",
            .es: "Temporizador de enfoque"
        ],
        "micro.a11y.load_more": [
            .ptBR: "Carregar mais relatórios",
            .en: "Load more reports",
            .es: "Cargar más informes"
        ],
        "micro.a11y.long_press": [
            .ptBR: "Pressione e segure para escolher uma reação",
            .en: "Long press to choose a reaction",
            .es: "Mantén presionado para elegir una reacción"
        ],
        "micro.a11y.max_price": [
            .ptBR: "Preço máximo",
            .en: "Maximum price",
            .es: "Precio máximo"
        ],
        "micro.a11y.min_price": [
            .ptBR: "Preço mínimo",
            .en: "Minimum price",
            .es: "Precio mínimo"
        ],
        "micro.a11y.mountain_photo": [
            .ptBR: "Foto da montanha, %d curtidas",
            .en: "Mountain photo, %d likes",
            .es: "Foto de la montaña, con %d me gusta"
        ],
        "micro.a11y.mountain_album": [
            .ptBR: "Álbum da viagem à montanha",
            .en: "Mountain trip album",
            .es: "Álbum del viaje a la montaña"
        ],
        "micro.a11y.next_photo": [
            .ptBR: "Próxima foto",
            .en: "Next photo",
            .es: "Foto siguiente"
        ],
        "micro.a11y.not_now": [
            .ptBR: "Agora não",
            .en: "Not now",
            .es: "Ahora no"
        ],
        "micro.a11y.notifications": [
            .ptBR: "Notificações",
            .en: "Notifications",
            .es: "Notificaciones"
        ],
        "micro.a11y.onboarding_page": [
            .ptBR: "Página de introdução %d de 3, %@",
            .en: "Onboarding page %d of 3, %@",
            .es: "Página de introducción %d de 3, %@"
        ],
        "micro.a11y.open_search": [
            .ptBR: "Abrir busca",
            .en: "Open search",
            .es: "Abrir búsqueda"
        ],
        "micro.a11y.password_strength": [
            .ptBR: "Força da senha",
            .en: "Password strength",
            .es: "Fortaleza de la contraseña"
        ],
        "micro.a11y.period": [
            .ptBR: "Período",
            .en: "Period",
            .es: "Período"
        ],
        "micro.a11y.photo_of": [
            .ptBR: "Foto %d de 4, %@",
            .en: "Photo %d of 4, %@",
            .es: "Foto %d de 4, %@"
        ],
        "micro.a11y.previous_photo": [
            .ptBR: "Foto anterior",
            .en: "Previous photo",
            .es: "Foto anterior"
        ],
        "micro.a11y.rating": [
            .ptBR: "Avaliação",
            .en: "Rating",
            .es: "Calificación"
        ],
        "micro.a11y.react": [
            .ptBR: "Reagir à publicação",
            .en: "React to post",
            .es: "Reaccionar a la publicación"
        ],
        "micro.a11y.react_with": [
            .ptBR: "Reagir com %@",
            .en: "React with %@",
            .es: "Reaccionar con %@"
        ],
        "micro.a11y.remove_coupon": [
            .ptBR: "Remover cupom",
            .en: "Remove coupon",
            .es: "Quitar cupón"
        ],
        "micro.a11y.reorder_item": [
            .ptBR: "Reordenar %@",
            .en: "Reorder %@",
            .es: "Reordenar %@"
        ],
        "micro.a11y.reset_permission": [
            .ptBR: "Redefinir demonstração de permissão",
            .en: "Reset permission demo",
            .es: "Restablecer demostración de permiso"
        ],
        "micro.a11y.reset_steps": [
            .ptBR: "Redefinir passos",
            .en: "Reset steps",
            .es: "Restablecer pasos"
        ],
        "micro.a11y.reset_timer": [
            .ptBR: "Redefinir temporizador",
            .en: "Reset timer",
            .es: "Restablecer temporizador"
        ],
        "micro.a11y.simulate_reply": [
            .ptBR: "Simular resposta recebida",
            .en: "Simulate incoming reply",
            .es: "Simular respuesta recibida"
        ],
        "micro.a11y.step_goal": [
            .ptBR: "Meta de passos",
            .en: "Step goal",
            .es: "Meta de pasos"
        ],
        "micro.a11y.turn_notifications": [
            .ptBR: "Ativar notificações",
            .en: "Turn on notifications",
            .es: "Activar notificaciones"
        ],
        "micro.a11y.undo_delete": [
            .ptBR: "Desfazer exclusão",
            .en: "Undo delete",
            .es: "Deshacer eliminación"
        ],
        "micro.a11y.verification": [
            .ptBR: "Código de verificação, 6 dígitos",
            .en: "Verification code, 6 digits",
            .es: "Código de verificación, 6 dígitos"
        ],
        "micro.a11y.storage": [
            .ptBR: "%@, %d gigabytes",
            .en: "%@, %d gigabytes",
            .es: "%@, %d gigabytes"
        ],
        "micro.a11y.day_events": [
            .ptBR: "%@ %@, %d eventos",
            .en: "%@ %@, %d events",
            .es: "%@ %@, %d eventos"
        ],
        "micro.a11y.appearance": [
            .ptBR: "Aparência %@",
            .en: "%@ appearance",
            .es: "Apariencia %@"
        ],
        "micro.a11y.not_rated": [
            .ptBR: "Sem avaliação",
            .en: "Not rated",
            .es: "Sin calificación"
        ],
        "micro.a11y.rating_value": [
            .ptBR: "%d de 5, %@",
            .en: "%d of 5, %@",
            .es: "%d de 5, %@"
        ],
        "micro.a11y.step_of": [
            .ptBR: "Passo %d, %@",
            .en: "Step %d, %@",
            .es: "Paso %d, %@"
        ],
        "micro.a11y.step_completed": [
            .ptBR: ", concluído, toque para voltar",
            .en: ", completed, tap to go back",
            .es: ", completado, toca para volver"
        ],
        "micro.a11y.day_done": [
            .ptBR: "Dia %d, concluído",
            .en: "Day %d, done",
            .es: "Día %d, completado"
        ],
        "micro.a11y.day_not_done": [
            .ptBR: "Dia %d, não concluído",
            .en: "Day %d, not done",
            .es: "Día %d, no completado"
        ],
        "micro.a11y.steps_value": [
            .ptBR: "%d de %d passos, %d por cento",
            .en: "%d of %d steps, %d percent",
            .es: "%d de %d pasos, %d por ciento"
        ],
        "micro.a11y.time_remaining": [
            .ptBR: "%@ restante",
            .en: "%@ remaining",
            .es: "%@ restante"
        ],
        "about.created_by": [
            .ptBR: "Criado por",
            .en: "Created by",
            .es: "Creado por"
        ],
        "about.support": [
            .ptBR: "Apoie o projeto no Ko-fi",
            .en: "Support the project on Ko-fi",
            .es: "Apoya el proyecto en Ko-fi"
        ],
        "about.tagline": [
            .ptBR: "Nós \u{2764}\u{FE0F} as cores",
            .en: "We \u{2764}\u{FE0F} Colors",
            .es: "Nosotros \u{2764}\u{FE0F} los colores"
        ],
        "color_meter.apply_palette": [
            .ptBR: "Aplicar ao projeto",
            .en: "Apply to project",
            .es: "Aplicar al proyecto"
        ],
        "color_meter.choose_color": [
            .ptBR: "Escolher cor",
            .en: "Choose color",
            .es: "Elegir color"
        ],
        "color_meter.cmyk": [
            .ptBR: "CMYK",
            .en: "CMYK",
            .es: "CMYK"
        ],
        "color_meter.convert_failed": [
            .ptBR: "Não foi possível converter a cor selecionada.",
            .en: "The selected color could not be converted.",
            .es: "No se pudo convertir el color seleccionado."
        ],
        "color_meter.hex": [
            .ptBR: "HEX",
            .en: "HEX",
            .es: "HEX"
        ],
        "color_meter.highlight": [
            .ptBR: "Destaque",
            .en: "Highlight",
            .es: "Destacado"
        ],
        "color_meter.hsl": [
            .ptBR: "HSL · matiz / saturação / luminosidade",
            .en: "HSL · hue / saturation / lightness",
            .es: "HSL · tono / saturación / luminosidad"
        ],
        "color_meter.hsv": [
            .ptBR: "HSV · matiz / saturação / valor",
            .en: "HSV · hue / saturation / value",
            .es: "HSV · tono / saturación / valor"
        ],
        "color_meter.neutral": [
            .ptBR: "Neutro",
            .en: "Neutral",
            .es: "Neutro"
        ],
        "color_meter.ocean": [
            .ptBR: "Oceano",
            .en: "Ocean",
            .es: "Océano"
        ],
        "color_meter.palette_applied": [
            .ptBR: "Paleta medida aplicada ao projeto",
            .en: "Measured color palette applied to the project",
            .es: "Paleta medida aplicada al proyecto"
        ],
        "color_meter.palette_description": [
            .ptBR: "Uma paleta harmônica baseada na cor selecionada.",
            .en: "A harmonious palette based on the selected color.",
            .es: "Una paleta armónica basada en el color seleccionado."
        ],
        "color_meter.palette_title": [
            .ptBR: "Paleta gerada",
            .en: "Generated palette",
            .es: "Paleta generada"
        ],
        "color_meter.pick_description": [
            .ptBR: "Use o seletor ou capture uma cor diretamente da tela.",
            .en: "Use the picker or sample a color directly from your screen.",
            .es: "Usa el selector o captura un color directamente de la pantalla."
        ],
        "color_meter.pick_title": [
            .ptBR: "Escolha ou capture uma cor",
            .en: "Choose or sample a color",
            .es: "Elige o captura un color"
        ],
        "color_meter.primary": [
            .ptBR: "Primária",
            .en: "Primary",
            .es: "Primaria"
        ],
        "color_meter.rgb": [
            .ptBR: "RGB",
            .en: "RGB",
            .es: "RGB"
        ],
        "color_meter.sample_screen": [
            .ptBR: "Capturar da tela",
            .en: "Sample screen",
            .es: "Capturar de la pantalla"
        ],
        "color_meter.secondary": [
            .ptBR: "Secundária",
            .en: "Secondary",
            .es: "Secundaria"
        ],
        "color_meter.selected_color": [
            .ptBR: "Cor selecionada",
            .en: "Selected color",
            .es: "Color seleccionado"
        ],
        "color_meter.values_title": [
            .ptBR: "Valores da cor",
            .en: "Color values",
            .es: "Valores del color"
        ],
        "common.cancel": [
            .ptBR: "Cancelar",
            .en: "Cancel",
            .es: "Cancelar"
        ],
        "common.remove": [
            .ptBR: "Remover",
            .en: "Remove",
            .es: "Quitar"
        ],
        "file.import_failed": [
            .ptBR: "Falha ao importar arquivo: %@",
            .en: "Could not import file: %@",
            .es: "No se pudo importar el archivo: %@"
        ],
        "file.open": [
            .ptBR: "Abrir…",
            .en: "Open…",
            .es: "Abrir…"
        ],
        "file.save": [
            .ptBR: "Salvar",
            .en: "Save",
            .es: "Guardar"
        ],
        "file.save_as": [
            .ptBR: "Salvar como…",
            .en: "Save As…",
            .es: "Guardar como…"
        ],
        "fonts.applied": [
            .ptBR: "Fonte %@ aplicada à prévia.",
            .en: "Font %@ applied to the preview.",
            .es: "Fuente %@ aplicada a la vista previa."
        ],
        "fonts.apply_failed": [
            .ptBR: "Não foi possível carregar a fonte selecionada.",
            .en: "Could not load the selected font.",
            .es: "No se pudo cargar la fuente seleccionada."
        ],
        "fonts.choose": [
            .ptBR: "Escolher fonte",
            .en: "Choose font",
            .es: "Elegir fuente"
        ],
        "fonts.drop_here": [
            .ptBR: "Arraste e solte uma fonte aqui",
            .en: "Drop a font file here",
            .es: "Suelta una fuente aquí"
        ],
        "fonts.drop_receive_failed": [
            .ptBR: "Falha ao receber o arquivo de fonte: %@",
            .en: "Could not receive the font file: %@",
            .es: "No se pudo recibir el archivo de fuente: %@"
        ],
        "fonts.drop_register_failed": [
            .ptBR: "Não foi possível registrar a fonte solta.",
            .en: "Could not register the dropped font.",
            .es: "No se pudo registrar la fuente soltada."
        ],
        "fonts.loaded": [
            .ptBR: "Fonte carregada: %@",
            .en: "Font loaded: %@",
            .es: "Fuente cargada: %@"
        ],
        "fonts.removed": [
            .ptBR: "Fonte personalizada removida.",
            .en: "Custom font removed.",
            .es: "Fuente personalizada eliminada."
        ],
        "fonts.sample": [
            .ptBR: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce fermentum nulla non sem rutrum dapibus. Integer congue sagittis neque et imperdiet. Integer luctus orci eget malesuada elementum. Aenean eget lectus urna. Nulla vehicula odio eu nunc vulputate finibus. Praesent posuere pellentesque elit ut gravida. Mauris venenatis at tellus id porta. Nam tempor magna eu finibus volutpat. Maecenas malesuada nisi nec nulla viverra, quis interdum nibh commodo. Donec risus risus, mollis a sapien vel, sollicitudin luctus neque",
            .en: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce fermentum nulla non sem rutrum dapibus. Integer congue sagittis neque et imperdiet. Integer luctus orci eget malesuada elementum. Aenean eget lectus urna. Nulla vehicula odio eu nunc vulputate finibus. Praesent posuere pellentesque elit ut gravida. Mauris venenatis at tellus id porta. Nam tempor magna eu finibus volutpat. Maecenas malesuada nisi nec nulla viverra, quis interdum nibh commodo. Donec risus risus, mollis a sapien vel, sollicitudin luctus neque",
            .es: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce fermentum nulla non sem rutrum dapibus. Integer congue sagittis neque et imperdiet. Integer luctus orci eget malesuada elementum. Aenean eget lectus urna. Nulla vehicula odio eu nunc vulputate finibus. Praesent posuere pellentesque elit ut gravida. Mauris venenatis at tellus id porta. Nam tempor magna eu finibus volutpat. Maecenas malesuada nisi nec nulla viverra, quis interdum nibh commodo. Donec risus risus, mollis a sapien vel, sollicitudin luctus neque"
        ],
        "fonts.text_size": [
            .ptBR: "Tamanho do texto",
            .en: "Text size",
            .es: "Tamaño del texto"
        ],
        "fonts.title": [
            .ptBR: "Fontes",
            .en: "Fonts",
            .es: "Fuentes"
        ],
        "help.animations": [
            .ptBR: "Animações",
            .en: "Animations",
            .es: "Animaciones"
        ],
        "help.animations.detail": [
            .ptBR: "Explore a biblioteca de animações em tela cheia, escolha uma interação e ajuste a duração e a velocidade. O código Swift gerado acompanha a seleção atual.",
            .en: "Explore the full-screen animation library, choose an effect, and tune duration and speed. Generated Swift code follows the current selection.",
            .es: "Explora la biblioteca de animaciones a pantalla completa, elige un efecto y ajusta la duración y la velocidad. El código Swift generado sigue la selección actual."
        ],
        "help.color_meter": [
            .ptBR: "Medidor de cores",
            .en: "Color meter",
            .es: "Medidor de colores"
        ],
        "help.color_meter.detail": [
            .ptBR: "Escolha uma cor ou use o conta-gotas para capturá-la da tela. Consulte os valores HEX, RGB, CMYK, HSL e HSV e aplique a paleta gerada.",
            .en: "Choose a color or sample one from the screen with the eyedropper. Inspect HEX, RGB, CMYK, HSL, and HSV values and apply the generated palette.",
            .es: "Elige un color o usa el cuentagotas para capturarlo de la pantalla. Consulta los valores HEX, RGB, CMYK, HSL y HSV y aplica la paleta generada."
        ],
        "help.export": [
            .ptBR: "Exportar código e cores",
            .en: "Export code and colors",
            .es: "Exportar código y colores"
        ],
        "help.export.detail": [
            .ptBR: "Copie os trechos de código gerados. Salvar grava a paleta em JSON no local escolhido; Salvar como grava paleta, animação, transição, microinteração ou mapa em JSON para reabrir depois.",
            .en: "Copy the generated code snippets. Save writes the palette as JSON to a chosen location; Save As saves a palette, animation, transition, micro-interaction, or map as JSON for reopening.",
            .es: "Copia los fragmentos de código generados. Guardar escribe la paleta en JSON en la ubicación elegida; Guardar como permite guardar una paleta, animación, transición, microinteracción o mapa en JSON para volver a abrirlos."
        ],
        "help.fonts": [
            .ptBR: "Fontes e tipografia",
            .en: "Fonts and typography",
            .es: "Fuentes y tipografía"
        ],
        "help.fonts.detail": [
            .ptBR: "Arraste um arquivo de fonte para a área indicada. Edite o texto e o tamanho para ver a fonte aplicada no editor.",
            .en: "Drop a font file onto the target. Edit the sample text and size to see the font applied in the editor.",
            .es: "Arrastra un archivo de fuente al área indicada. Edita el texto y el tamaño para ver la fuente aplicada en el editor."
        ],
        "help.icons": [
            .ptBR: "Ícones do app",
            .en: "App icons",
            .es: "Iconos de la app"
        ],
        "help.icons.detail": [
            .ptBR: "Carregue um PNG sRGB quadrado de 1024 × 1024 para criar variantes original, Dark e Tinted e salvar as variantes em PNG. Clique em Exportar conjunto de ícones, escolha macOS ou iOS e salve o arquivo ZIP.",
            .en: "Load a square 1024 × 1024 sRGB PNG to create Original, Dark, and Tinted variants and save the variants as PNG. Click Export icon set, choose macOS or iOS, and save the ZIP.",
            .es: "Carga un PNG sRGB cuadrado de 1024 × 1024 para crear variantes Original, Dark y Tinted y guardar las variantes en PNG. Haz clic en Exportar conjunto de iconos, elige macOS o iOS y guarda el ZIP."
        ],
        "help.image": [
            .ptBR: "Extrair cores de imagem",
            .en: "Extract colors from an image",
            .es: "Extraer colores de una imagen"
        ],
        "help.image.detail": [
            .ptBR: "Arraste uma imagem PNG, JPEG, HEIC ou TIFF para o painel, ou clique nele para escolher o arquivo. A imagem aparece inteira, com uma animação suave, e as cores dominantes surgem abaixo, numeradas como Cor 1, Cor 2 e assim por diante. A paleta do projeto também é atualizada.",
            .en: "Drag a PNG, JPEG, HEIC, or TIFF image onto the panel, or click it to choose a file. The full image is revealed with a smooth animation and the dominant colors appear below, numbered Color 1, Color 2, and so on. The project palette is updated as well.",
            .es: "Arrastra una imagen PNG, JPEG, HEIC o TIFF al panel, o haz clic en él para elegir el archivo. La imagen se muestra completa con una animación suave y los colores dominantes aparecen debajo, numerados como Color 1, Color 2 y así sucesivamente. La paleta del proyecto también se actualiza."
        ],
        "help.interactions": [
            .ptBR: "Microinterações",
            .en: "Micro-interactions",
            .es: "Microinteracciones"
        ],
        "help.interactions.detail": [
            .ptBR: "Teste respostas visuais curtas para controles e componentes. Selecione uma interação para visualizar e gerar o código correspondente.",
            .en: "Preview brief visual responses for controls and components. Select an interaction to preview it and generate matching code.",
            .es: "Prueba respuestas visuales breves para controles y componentes. Selecciona una interacción para verla y generar el código correspondiente."
        ],
        "help.map": [
            .ptBR: "MapKit 3D",
            .en: "MapKit 3D",
            .es: "MapKit 3D"
        ],
        "help.map.detail": [
            .ptBR: "Ajuste o estilo, a inclinação, a direção e a distância com os controles neumórficos, ou use sua localização com permissão. A prévia acompanha os valores, e o botão Copiar código copia o SwiftUI/MapKit gerado.",
            .en: "Adjust style, pitch, heading, and distance with the neumorphic controls, or use your location with permission. The preview follows these values, and the Copy code button copies the generated SwiftUI/MapKit.",
            .es: "Ajusta el estilo, la inclinación, la dirección y la distancia con los controles neumórficos, o usa tu ubicación con permiso. La vista previa refleja los valores y el botón Copiar código copia el SwiftUI/MapKit generado."
        ],
        "help.menu": [
            .ptBR: "Ajuda do VibeUI",
            .en: "VibeUI Help",
            .es: "Ayuda de VibeUI"
        ],
        "help.palette": [
            .ptBR: "Paletas",
            .en: "Palettes",
            .es: "Paletas"
        ],
        "help.palette.detail": [
            .ptBR: "Escolha um preset ou gere uma paleta pela teoria das cores. Edite tokens nos modos claro e escuro, ajuste valores em OKLCH/CIELAB e confira a prévia no iPhone.",
            .en: "Choose a preset or generate a color-theory-based palette. Edit light and dark tokens, tune OKLCH/CIELAB values, and review the iPhone preview.",
            .es: "Elige un preset o genera una paleta basada en teoría del color. Edita tokens claros y oscuros, ajusta valores OKLCH/CIELAB y revisa la vista previa del iPhone."
        ],
        "help.projects": [
            .ptBR: "Projetos e aparência",
            .en: "Projects and appearance",
            .es: "Proyectos y apariencia"
        ],
        "help.projects.detail": [
            .ptBR: "Use a barra lateral para alternar entre áreas, claro/escuro para testar a aparência e Abrir, Salvar e Salvar como no menu Arquivo. As alterações da paleta são salvas automaticamente. O idioma acompanha a preferência do sistema em português, inglês ou espanhol.",
            .en: "Use the sidebar to switch workspaces, Light/Dark to test appearance, and Open, Save, and Save As in the File menu. Palette changes autosave. The interface follows the system language in Portuguese, English, or Spanish.",
            .es: "Usa la barra lateral para cambiar de espacio, claro/oscuro para probar la apariencia y Abrir, Guardar y Guardar como en el menú Archivo. Los cambios de paleta se guardan automáticamente. La interfaz sigue el idioma del sistema en portugués, inglés o español."
        ],
        "help.subtitle": [
            .ptBR: "Guia dos recursos do VibeUI.",
            .en: "A guide to VibeUI features.",
            .es: "Guía de las funciones de VibeUI."
        ],
        "help.title": [
            .ptBR: "Ajuda",
            .en: "Help",
            .es: "Ayuda"
        ],
        "help.transitions": [
            .ptBR: "Transições",
            .en: "Transitions",
            .es: "Transiciones"
        ],
        "help.transitions.detail": [
            .ptBR: "Navegue pelas transições disponíveis, ajuste as opções de movimento e visualize o resultado antes de copiar o código Swift.",
            .en: "Browse available transitions, adjust motion options, and preview the result before copying Swift code.",
            .es: "Explora las transiciones disponibles, ajusta las opciones de movimiento y previsualiza el resultado antes de copiar el código Swift."
        ],
        "help.updates": [
            .ptBR: "Atualizações",
            .en: "Updates",
            .es: "Actualizaciones"
        ],
        "help.updates.detail": [
            .ptBR: "No menu do app, escolha Verificar atualizações… para consultar as versões publicadas e abrir o download DMG quando houver uma versão mais recente.",
            .en: "Choose Check for updates… from the app menu to check published releases and open the DMG download when a newer version is available.",
            .es: "Elige Buscar actualizaciones… en el menú de la app para consultar las versiones publicadas y abrir la descarga DMG cuando haya una versión más reciente."
        ],
        "image.choose": [
            .ptBR: "Escolher uma imagem ou arraste a imagem aqui",
            .en: "Choose an image or drag it here",
            .es: "Elige una imagen o arrástrala aquí"
        ],
        "image.color_number": [
            .ptBR: "Cor %d",
            .en: "Color %d",
            .es: "Color %d"
        ],
        "image.extract_description": [
            .ptBR: "Selecione uma imagem para extrair uma paleta. Os candidatos de cor e o contraste WCAG são avaliados antes de atualizar os tokens.",
            .en: "Select an image to extract a palette. Candidate colors and WCAG contrast are evaluated before tokens are updated.",
            .es: "Selecciona una imagen para extraer una paleta. Se evalúan los colores candidatos y el contraste WCAG antes de actualizar los tokens."
        ],
        "image.extract_title": [
            .ptBR: "Extrair de imagem",
            .en: "Extract from image",
            .es: "Extraer de imagen"
        ],
        "image.extracted_count": [
            .ptBR: "%d cores",
            .en: "%d colors",
            .es: "%d colores"
        ],
        "image.extracted_palette": [
            .ptBR: "Cores extraídas",
            .en: "Extracted colors",
            .es: "Colores extraídos"
        ],
        "image.formats": [
            .ptBR: "PNG, JPEG, HEIC ou TIFF",
            .en: "PNG, JPEG, HEIC, or TIFF",
            .es: "PNG, JPEG, HEIC o TIFF"
        ],
        "image.no_image.description": [
            .ptBR: "Escolha uma imagem para ver as cores extraídas aqui.",
            .en: "Choose an image to see extracted colors here.",
            .es: "Elige una imagen para ver aquí los colores extraídos."
        ],
        "image.no_image.title": [
            .ptBR: "Nenhuma imagem carregada",
            .en: "No image loaded",
            .es: "No hay ninguna imagen cargada"
        ],
        "image.read_failed": [
            .ptBR: "Não foi possível ler a imagem: %@",
            .en: "Could not read the image: %@",
            .es: "No se pudo leer la imagen: %@"
        ],
        "map.location.error": [
            .ptBR: "Não foi possível obter sua localização. Tente novamente.",
            .en: "Could not determine your location. Please try again.",
            .es: "No se pudo obtener tu ubicación. Inténtalo de nuevo."
        ],
        "map.location.permission_error": [
            .ptBR: "A localização está desativada ou não foi autorizada. Verifique os Serviços de Localização nos Ajustes do Sistema.",
            .en: "Location is disabled or permission was denied. Check Location Services in System Settings.",
            .es: "La ubicación está desactivada o no se ha autorizado. Comprueba los Servicios de localización en Ajustes del Sistema."
        ],
        "map.location.requesting": [
            .ptBR: "Localização do SO: Solicitando...",
            .en: "OS Location: Requesting...",
            .es: "Ubicación del SO: Solicitando..."
        ],
        "map.use_location": [
            .ptBR: "Usar minha localização",
            .en: "Use my location",
            .es: "Usar mi ubicación"
        ],
        "mode.color_meter": [
            .ptBR: "Medidor de Cores",
            .en: "Color Meter",
            .es: "Medidor de Color"
        ],
        "mode.color_meter.subtitle": [
            .ptBR: "Meça cores, consulte valores e gere uma paleta.",
            .en: "Measure colors, inspect values and generate a palette.",
            .es: "Mide colores, consulta valores y genera una paleta."
        ],
        "mode.fonts.subtitle": [
            .ptBR: "Visualize fontes personalizadas no editor de texto.",
            .en: "Preview custom fonts in the text editor.",
            .es: "Previsualiza fuentes personalizadas en el editor de texto."
        ],
        "mode.image_extraction.subtitle": [
            .ptBR: "Extraia cores de imagens para criar uma paleta.",
            .en: "Extract colors from images to create a palette.",
            .es: "Extrae colores de imágenes para crear una paleta."
        ],
        "save.choose_message": [
            .ptBR: "Escolha o conteúdo. Ele será salvo em JSON para reabrir no VibeUI.",
            .en: "Choose the content to save as JSON for reopening in VibeUI.",
            .es: "Elige el contenido que se guardará en JSON para abrirlo en VibeUI."
        ],
        "save.choose_title": [
            .ptBR: "O que deseja salvar?",
            .en: "What would you like to save?",
            .es: "¿Qué deseas guardar?"
        ],
        "save.content.animation": [
            .ptBR: "Animação",
            .en: "Animation",
            .es: "Animación"
        ],
        "save.content.interaction": [
            .ptBR: "Microinteração",
            .en: "Micro-interaction",
            .es: "Microinteracción"
        ],
        "save.content.map": [
            .ptBR: "Mapa",
            .en: "Map",
            .es: "Mapa"
        ],
        "save.content.palette": [
            .ptBR: "Paleta de cores",
            .en: "Color palette",
            .es: "Paleta de colores"
        ],
        "save.content.transition": [
            .ptBR: "Transição",
            .en: "Transition",
            .es: "Transición"
        ],
        "save.failed": [
            .ptBR: "Falha ao salvar o arquivo: %@",
            .en: "Could not save the file: %@",
            .es: "No se pudo guardar el archivo: %@"
        ],
        "save.invalid_content": [
            .ptBR: "O arquivo contém configurações inválidas ou desconhecidas.",
            .en: "The file contains invalid or unknown settings.",
            .es: "El archivo contiene configuraciones inválidas o desconocidas."
        ],
        "save.palette_title": [
            .ptBR: "Salvar paleta de cores",
            .en: "Save color palette",
            .es: "Guardar paleta de colores"
        ],
        "save.panel_title": [
            .ptBR: "Salvar: %@",
            .en: "Save: %@",
            .es: "Guardar: %@"
        ],
        "save.success": [
            .ptBR: "%@ salvo em JSON.",
            .en: "%@ saved as JSON.",
            .es: "%@ guardado en JSON."
        ],
        "save.unsupported_version": [
            .ptBR: "A versão deste arquivo não é compatível.",
            .en: "This file version is not supported.",
            .es: "La versión de este archivo no es compatible."
        ],
        "updates.available": [
            .ptBR: "Nova versão disponível: %@ → %@",
            .en: "A new version is available: %@ → %@",
            .es: "Hay una nueva versión disponible: %@ → %@"
        ],
        "updates.check_again": [
            .ptBR: "Verificar novamente",
            .en: "Check again",
            .es: "Volver a buscar"
        ],
        "updates.check_now": [
            .ptBR: "Verificar atualizações",
            .en: "Check for updates",
            .es: "Buscar actualizaciones"
        ],
        "updates.checking": [
            .ptBR: "Verificando atualizações…",
            .en: "Checking for updates…",
            .es: "Buscando actualizaciones…"
        ],
        "updates.download": [
            .ptBR: "Baixar DMG",
            .en: "Download DMG",
            .es: "Descargar DMG"
        ],
        "updates.failed": [
            .ptBR: "Não foi possível verificar atualizações: %@",
            .en: "Could not check for updates: %@",
            .es: "No se pudieron buscar actualizaciones: %@"
        ],
        "updates.idle": [
            .ptBR: "As atualizações ainda não foram verificadas.",
            .en: "Updates have not been checked yet.",
            .es: "Aún no se han buscado actualizaciones."
        ],
        "updates.menu": [
            .ptBR: "Verificar atualizações…",
            .en: "Check for updates…",
            .es: "Buscar actualizaciones…"
        ],
        "updates.none": [
            .ptBR: "Não há atualizações disponíveis.",
            .en: "No updates are available.",
            .es: "No hay actualizaciones disponibles."
        ],
        "updates.title": [
            .ptBR: "Atualizações do VibeUI",
            .en: "VibeUI Updates",
            .es: "Actualizaciones de VibeUI"
        ],
        "updates.up_to_date": [
            .ptBR: "Você está usando a versão %@. A versão mais recente é %@.",
            .en: "You are using version %@. The latest release is %@.",
            .es: "Estás usando la versión %@. La última versión es %@."
        ],
        "workspace.open.failed": [
            .ptBR: "Não foi possível abrir o arquivo: %@",
            .en: "Could not open the file: %@",
            .es: "No se pudo abrir el archivo: %@"
        ],
        "workspace.open.title": [
            .ptBR: "Abrir arquivo VibeUI",
            .en: "Open VibeUI file",
            .es: "Abrir archivo VibeUI"
        ],
        "mode.group.origins": [
            .ptBR: "ORIGENS",
            .en: "ORIGINS",
            .es: "ORÍGENES"
        ],
        "projects.delete_saved": [
            .ptBR: "Excluir paleta salva",
            .en: "Delete Saved Palette",
            .es: "Eliminar paleta guardada"
        ],
        "projects.delete.title": [
            .ptBR: "Excluir a paleta salva?",
            .en: "Delete the saved palette?",
            .es: "¿Eliminar la paleta guardada?"
        ],
        "projects.delete.message": [
            .ptBR: "O arquivo salvo neste Mac será removido. A paleta aberta continua na tela.",
            .en: "The file saved on this Mac will be removed. The open palette stays on screen.",
            .es: "El archivo guardado en este Mac se eliminará. La paleta abierta seguirá en pantalla."
        ],
        "projects.delete.confirm": [
            .ptBR: "Excluir",
            .en: "Delete",
            .es: "Eliminar"
        ],
        "projects.deleted": [
            .ptBR: "Paleta salva excluída.",
            .en: "Saved palette deleted.",
            .es: "Paleta guardada eliminada."
        ],
        "projects.nothing_saved": [
            .ptBR: "Nenhuma paleta salva para excluir.",
            .en: "No saved palette to delete.",
            .es: "No hay paleta guardada para eliminar."
        ],
        "map.preview.title": [
            .ptBR: "Prévia do local",
            .en: "Place preview",
            .es: "Vista previa del lugar"
        ],
        "map.preview.subtitle": [
            .ptBR: "Digite coordenadas ou volte para Campinas e veja o marcador no mapa.",
            .en: "Type coordinates or return to Campinas and see the marker on the map.",
            .es: "Escribe coordenadas o vuelve a Campinas y mira el marcador en el mapa."
        ],
        "updates.error.installed_version": [
            .ptBR: "Não foi possível determinar a versão instalada do app.",
            .en: "The installed app version could not be determined.",
            .es: "No se pudo determinar la versión instalada de la app."
        ],
        "updates.error.invalid_version": [
            .ptBR: "A versão '%@' não é compatível.",
            .en: "The version string '%@' is not supported.",
            .es: "La versión '%@' no es compatible."
        ],
        "updates.error.invalid_response": [
            .ptBR: "O GitHub retornou uma resposta de versão inválida.",
            .en: "GitHub returned an invalid release response.",
            .es: "GitHub devolvió una respuesta de versión inválida."
        ],
        "updates.error.http": [
            .ptBR: "O GitHub retornou HTTP %d.",
            .en: "GitHub returned HTTP %d.",
            .es: "GitHub devolvió HTTP %d."
        ],
        "map.reset": [
            .ptBR: "Redefinir",
            .en: "Reset",
            .es: "Restablecer"
        ],
        "map.selected_location": [
            .ptBR: "Localização selecionada",
            .en: "Selected location",
            .es: "Ubicación seleccionada"
        ],
        "map.invalid_latitude": [
            .ptBR: "Latitude inválida. Informe um valor entre -90 e 90.",
            .en: "Invalid latitude. Enter a value between -90 and 90.",
            .es: "Latitud inválida. Introduce un valor entre -90 y 90."
        ],
        "map.invalid_longitude": [
            .ptBR: "Longitude inválida. Informe um valor entre -180 e 180.",
            .en: "Invalid longitude. Enter a value between -180 and 180.",
            .es: "Longitud inválida. Introduce un valor entre -180 y 180."
        ],
        "surface.nav_title": [
            .ptBR: "Início",
            .en: "Home",
            .es: "Inicio"
        ],
        "surface.search_placeholder": [
            .ptBR: "Buscar",
            .en: "Search",
            .es: "Buscar"
        ],
        "surface.card_body": [
            .ptBR: "Primária, secundária e destaque aplicadas a componentes diferentes.",
            .en: "Primary, secondary and accent applied to different components.",
            .es: "Primario, secundario y acento aplicados a componentes distintos."
        ],
        "surface.secondary_action": [
            .ptBR: "Secundária",
            .en: "Secondary",
            .es: "Secundaria"
        ],
        "surface.list_notifications": [
            .ptBR: "Notificações",
            .en: "Notifications",
            .es: "Notificaciones"
        ],
        "surface.list_appearance": [
            .ptBR: "Aparência",
            .en: "Appearance",
            .es: "Apariencia"
        ],
        "surface.list_privacy": [
            .ptBR: "Privacidade",
            .en: "Privacy",
            .es: "Privacidad"
        ],
        "surface.progress_label": [
            .ptBR: "Progresso",
            .en: "Progress",
            .es: "Progreso"
        ],
        "surface.tab_home": [
            .ptBR: "Início",
            .en: "Home",
            .es: "Inicio"
        ],
        "surface.tab_search": [
            .ptBR: "Buscar",
            .en: "Search",
            .es: "Buscar"
        ],
        "surface.tab_favorites": [
            .ptBR: "Favoritos",
            .en: "Favorites",
            .es: "Favoritos"
        ],
        "surface.tab_profile": [
            .ptBR: "Perfil",
            .en: "Profile",
            .es: "Perfil"
        ],
        "icon.export_confirm.title": [
            .ptBR: "Exportar conjunto de ícones",
            .en: "Export icon set",
            .es: "Exportar conjunto de iconos"
        ],
        "icon.export_confirm.message": [
            .ptBR: "%@ com %d tamanhos. Um único AppIcon.appiconset em ZIP, com Contents.json; no iOS, Dark e Tinted entram como aparências.",
            .en: "%@ with %d sizes. A single AppIcon.appiconset in a ZIP, with Contents.json; on iOS, Dark and Tinted ship as appearances.",
            .es: "%@ con %d tamaños. Un único AppIcon.appiconset en ZIP, con Contents.json; en iOS, Dark y Tinted van como apariencias."
        ],
        "icon.export_disabled_hint": [
            .ptBR: "Gere as variantes a partir de um PNG de 1024×1024 para exportar todos os tamanhos.",
            .en: "Generate the variants from a 1024×1024 PNG to export every size.",
            .es: "Genera las variantes desde un PNG de 1024×1024 para exportar todos los tamaños."
        ],
        "updates.ok": [
            .ptBR: "OK",
            .en: "OK",
            .es: "OK"
        ],
        "updates.back": [
            .ptBR: "Voltar",
            .en: "Back",
            .es: "Volver"
        ],
        "fonts.count.zero": [
            .ptBR: "0 fontes",
            .en: "0 fonts",
            .es: "0 fuentes"
        ],
        "fonts.count.one": [
            .ptBR: "1 fonte",
            .en: "1 font",
            .es: "1 fuente"
        ],
        ]

    static func string(_ key: String, language: AppLanguage) -> String {
        table[key]?[language] ?? table[key]?[.en] ?? key
    }

    static var allKeys: [String] {
        table.keys.sorted()
    }

    static func format(_ key: String, language: AppLanguage, _ args: CVarArg...) -> String {
        safeFormat(template: string(key, language: language), language: language, args: args)
    }

    static func stageString(_ key: String, language: AppLanguage) -> String {
        string(key, language: language)
    }

    static func stageFormat(_ key: String, language: AppLanguage, _ args: CVarArg...) -> String {
        safeFormat(template: stageString(key, language: language), language: language, args: args)
    }

    static func formatSpecifiers(in template: String) -> [String] {
        var specifiers: [String] = []
        var index = template.startIndex
        while index < template.endIndex {
            if template[index] == "%", let specifier = specifier(in: template, at: index) {
                if specifier != "%%" {
                    specifiers.append(specifier)
                }
                index = template.index(index, offsetBy: specifier.count)
            } else {
                index = template.index(after: index)
            }
        }
        return specifiers
    }

    private static func specifier(in template: String, at start: String.Index) -> String? {
        let rest = template[start...]
        if rest.hasPrefix("%%") {
            return "%%"
        }
        if rest.hasPrefix("%@") || rest.hasPrefix("%d") || rest.hasPrefix("%i") {
            return String(rest.prefix(2))
        }
        var cursor = template.index(after: start)
        var digits = ""
        if cursor < template.endIndex, template[cursor] == "." {
            cursor = template.index(after: cursor)
            while cursor < template.endIndex, template[cursor].isNumber {
                digits.append(template[cursor])
                cursor = template.index(after: cursor)
            }
            if !digits.isEmpty, cursor < template.endIndex, template[cursor] == "f" {
                return "%." + digits + "f"
            }
            return nil
        }
        while cursor < template.endIndex, template[cursor].isNumber {
            digits.append(template[cursor])
            cursor = template.index(after: cursor)
        }
        if !digits.isEmpty, cursor < template.endIndex, template[cursor] == "d" || template[cursor] == "i" {
            return "%" + digits + String(template[cursor])
        }
        return nil
    }

    private static func safeFormat(template: String, language: AppLanguage, args: [CVarArg]) -> String {
        let locale = Locale(identifier: language.rawValue)
        var result = ""
        var argumentIndex = 0
        var index = template.startIndex
        while index < template.endIndex {
            guard template[index] == "%", let specifier = specifier(in: template, at: index) else {
                result.append(template[index])
                index = template.index(after: index)
                continue
            }
            index = template.index(index, offsetBy: specifier.count)
            if specifier == "%%" {
                result.append("%")
                continue
            }
            guard argumentIndex < args.count else {
                continue
            }
            let argument = normalized(args[argumentIndex], for: specifier)
            argumentIndex += 1
            result += String(format: specifier, locale: locale, arguments: [argument])
        }
        return result
    }

    private static func normalized(_ argument: CVarArg, for specifier: String) -> CVarArg {
        if specifier.hasSuffix("f") {
            if let value = argument as? Double {
                return value
            }
            if let value = argument as? Int {
                return Double(value)
            }
            return 0.0
        }
        if specifier.hasSuffix("d") || specifier.hasSuffix("i") {
            if let value = argument as? Int {
                return value
            }
            if let value = argument as? Double {
                return Int(value)
            }
            return 0
        }
        if let value = argument as? String {
            return value
        }
        if let value = argument as? NSString {
            return value as String
        }
        return String(describing: argument)
    }
}

