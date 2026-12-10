import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case ptBR = "pt-BR"
    case en = "en"
    case es = "es"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .ptBR: return "PT-BR"
        case .en: return "EN"
        case .es: return "ES"
        }
    }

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
        "micro.state_active": [.ptBR: "Estado: Active_Loop", .en: "State: Active_Loop", .es: "Estado: Active_Loop"],
        "micro.card.vehicle": [.ptBR: "Veículo • ABC-1D23", .en: "Vehicle • ABC-1D23", .es: "Vehículo • ABC-1D23"],
        "micro.card.identified_track": [.ptBR: "Faixa identificada", .en: "Track identified", .es: "Pista identificada"],
        "micro.card.spring_pop": [.ptBR: "Compressão e salto!", .en: "Squeeze and bounce!", .es: "¡Compresión y rebote!"],
        "micro.card.spring_ready": [.ptBR: "Mola elástica", .en: "Elastic spring", .es: "Resorte elástico"],
        "micro.card.state_machine": [.ptBR: "Transição entre estados", .en: "State transition", .es: "Transición de estados"],
        "micro.card.fluid_background": [.ptBR: "Fundo fluido", .en: "Fluid background", .es: "Fondo fluido"],
        "micro.card.shape_morph": [.ptBR: "Transformação de formas", .en: "Shape morphing", .es: "Transformación de formas"],
        "micro.card.layered_blur": [.ptBR: "Desfoque em camadas", .en: "Layered blur", .es: "Desenfoque por capas"],
        "micro.state_idle": [.ptBR: "Estado: Idle_Ready", .en: "State: Idle_Ready", .es: "Estado: Idle_Ready"],
        "micro.custom_flip": [.ptBR: "Transição de giro personalizada", .en: "Custom flip transition", .es: "Transición de giro personalizada"],
        "micro.rounded_path": [.ptBR: "Traçado retangular arredondado", .en: "Rounded rectangle path", .es: "Trazado rectangular redondeado"],
        "micro.circle_path": [.ptBR: "Traçado circular", .en: "Circle path", .es: "Trazado circular"],
        "micro.founder_tier": [.ptBR: "NÍVEL • FUNDADOR", .en: "TIER • FOUNDER", .es: "NIVEL • FUNDADOR"],
        "micro.live": [.ptBR: "AO VIVO", .en: "LIVE", .es: "EN VIVO"],
        "micro.spring_values": [.ptBR: "amortecimento: 0.55 • velocidade: 0.8", .en: "damping: 0.55 • velocity: 0.8", .es: "amortiguación: 0.55 • velocidad: 0.8"],
        "micro.vibrancy_layers": [.ptBR: "Camadas de efeito vibrante", .en: "Vibrancy effect layering", .es: "Capas de efecto vibrante"],
        "palette.oklch_surface": [.ptBR: "Superfície OKLCH", .en: "OKLCH Surface", .es: "Superficie OKLCH"],
        "updates.error.installed_version": [.ptBR: "Não foi possível determinar a versão instalada do app.", .en: "The installed app version could not be determined.", .es: "No se pudo determinar la versión instalada de la app."],
        "updates.error.invalid_version": [.ptBR: "A versão '%@' não é compatível.", .en: "The version string '%@' is not supported.", .es: "La versión '%@' no es compatible."],
        "updates.error.invalid_response": [.ptBR: "O GitHub retornou uma resposta de versão inválida.", .en: "GitHub returned an invalid release response.", .es: "GitHub devolvió una respuesta de versión inválida."],
        "updates.error.http": [.ptBR: "O GitHub retornou HTTP %d.", .en: "GitHub returned HTTP %d.", .es: "GitHub devolvió HTTP %d."],
        "map.reset": [.ptBR: "Padrão", .en: "Reset", .es: "Restablecer"],
        "map.selected_location": [.ptBR: "Localização selecionada", .en: "Selected location", .es: "Ubicación seleccionada"],
        "map.invalid_latitude": [.ptBR: "Latitude inválida. Informe um valor entre -90 e 90.", .en: "Invalid latitude. Enter a value between -90 and 90.", .es: "Latitud inválida. Introduce un valor entre -90 y 90."],
        "map.invalid_longitude": [.ptBR: "Longitude inválida. Informe um valor entre -180 e 180.", .en: "Invalid longitude. Enter a value between -180 and 180.", .es: "Longitud inválida. Introduce un valor entre -180 y 180."],
        "micro.space.design": [.ptBR: "Design", .en: "Design", .es: "Diseño"],
        "micro.space.code": [.ptBR: "Código", .en: "Code", .es: "Código"],
        "micro.space.tokens": [.ptBR: "Tokens", .en: "Tokens", .es: "Tokens"],
        "micro.gain": [.ptBR: "GANHO", .en: "GAIN", .es: "GANANCIA"],
        "micro.match": [.ptBR: "COMBINOU!", .en: "MATCH!", .es: "¡COINCIDENCIA!"],
        "micro.hold": [.ptBR: "Segure", .en: "Hold", .es: "Mantén"],
        "micro.night_price": [.ptBR: "R$ 680 / noite • ★ 4.98", .en: "R$ 680 / night • ★ 4.98", .es: "R$ 680 / noche • ★ 4.98"],
        "micro.shaders_60fps": [.ptBR: "Shaders Metal a 60 fps", .en: "Metal shaders at 60 fps", .es: "Shaders Metal a 60 fps"],
        "animations.category.metal": [.ptBR: "Shaders Metal GPU", .en: "Metal GPU Shaders", .es: "Shaders Metal GPU"],
        "animations.category.physics": [.ptBR: "Física SpriteKit", .en: "SpriteKit Physics", .es: "Física SpriteKit"],
        "animations.category.layers": [.ptBR: "Camadas Core Animation", .en: "Core Animation Layers", .es: "Capas Core Animation"],
        "animations.category.spatial": [.ptBR: "RealityKit 3D espacial", .en: "RealityKit 3D Spatial", .es: "RealityKit 3D espacial"],
        "animations.category.aurora": [.ptBR: "Aurora e céu", .en: "Aurora & Sky", .es: "Aurora y cielo"],
        "animations.category.mesh": [.ptBR: "Malha e fluidos", .en: "Mesh & Fluid", .es: "Malla y fluidos"],
        "animations.category.kinetic": [.ptBR: "Cinético e espacial", .en: "Kinetic & Spatial", .es: "Cinético y espacial"],
        "animations.category.particles": [.ptBR: "Partículas e editorial", .en: "Particles & Editorial", .es: "Partículas y editorial"],
        "micro.category.glass": [.ptBR: "Efeitos de vidro", .en: "Glass effects", .es: "Efectos de vidrio"],
        "micro.category.navigation": [.ptBR: "Navegação", .en: "Navigation", .es: "Navegación"],
        "micro.category.commerce": [.ptBR: "Comércio e mídia", .en: "Commerce & Media", .es: "Comercio y medios"],
        "micro.category.feedback": [.ptBR: "Resposta e física", .en: "Feedback & Physics", .es: "Respuesta y física"],
        "micro.category.controls": [.ptBR: "Controles", .en: "Controls", .es: "Controles"],
        "micro.category.reality": [.ptBR: "RealityKit 3D", .en: "RealityKit 3D", .es: "RealityKit 3D"],
        "micro.category.opensource": [.ptBR: "Criações de código aberto", .en: "Open Source Craft", .es: "Creaciones de código abierto"],
        "workspace.studio": [.ptBR: "Estúdio", .en: "Studio", .es: "Estudio"],
        "phone.savings_detail": [.ptBR: "de R$ 6.300,00 · faltam R$ 2.020", .en: "of R$ 6,300.00 · R$ 2,020 left", .es: "de R$ 6.300,00 · faltan R$ 2.020"],
        "phone.housing": [.ptBR: "Moradia", .en: "Housing", .es: "Vivienda"],
        "phone.groceries": [.ptBR: "Mercado", .en: "Groceries", .es: "Mercado"],
        "phone.leisure": [.ptBR: "Lazer", .en: "Leisure", .es: "Ocio"],
        "phone.salary": [.ptBR: "Salário — Studio", .en: "Salary — Studio", .es: "Salario — Studio"],
        "phone.salary_detail": [.ptBR: "Hoje · Conta corrente", .en: "Today · Checking", .es: "Hoy · Cuenta corriente"],
        "phone.supermarket": [.ptBR: "Supermercado", .en: "Supermarket", .es: "Supermercado"],
        "phone.supermarket_detail": [.ptBR: "Ontem · Cartão", .en: "Yesterday · Card", .es: "Ayer · Tarjeta"],
        "phone.tab.home": [.ptBR: "Início", .en: "Home", .es: "Inicio"],
        "phone.tab.statement": [.ptBR: "Extrato", .en: "Activity", .es: "Movimientos"],
        "phone.tab.add": [.ptBR: "Adicionar", .en: "Add", .es: "Añadir"],
        "phone.tab.cards": [.ptBR: "Cartões", .en: "Cards", .es: "Tarjetas"],
        "phone.tab.profile": [.ptBR: "Perfil", .en: "Profile", .es: "Perfil"],
        "fonts.count.zero": [.ptBR: "0 fontes", .en: "0 fonts", .es: "0 fuentes"],
        "fonts.count.one": [.ptBR: "1 fonte", .en: "1 font", .es: "1 fuente"],
        "app.tagline": [
            .ptBR: "Estúdio Criativo de Cores & Motion",
            .en: "Creative Color & Motion Studio",
            .es: "Estudio Creativo de Color y Motion"
        ],
        "updates.none": [
            .ptBR: "Não há atualizações disponíveis.",
            .en: "No updates are available.",
            .es: "No hay actualizaciones disponibles."
        ],
        "app.toggle_theme": [
            .ptBR: "Alternar Aparência Claro/Escuro",
            .en: "Toggle Light/Dark Appearance",
            .es: "Alternar Tema Claro/Oscuro"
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
        "tokens.reset": [
            .ptBR: "Restaurar Paleta Padrão",
            .en: "Reset Default Palette",
            .es: "Restaurar Paleta Predeterminada"
        ],
        "tokens.add": [
            .ptBR: "Adicionar Token",
            .en: "Add Token",
            .es: "Añadir Token"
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
            .ptBR: "Comparação lado a lado Light Mode vs. Dark Mode • Referência perceptual OKLCH",
            .en: "Side-by-side Light Mode vs. Dark Mode • OKLCH perceptual reference",
            .es: "Comparación lado a lado Light Mode vs. Dark Mode • Referencia perceptual OKLCH"
        ],
        "palette.generate_dark": [
            .ptBR: "Gerar Dark via OKLCH",
            .en: "Generate Dark via OKLCH",
            .es: "Generar Dark con OKLCH"
        ],
        "palette.generate_light": [
            .ptBR: "Gerar Light via OKLCH",
            .en: "Generate Light via OKLCH",
            .es: "Generar Light con OKLCH"
        ],
        "palette.quick_palettes": [
            .ptBR: "PALETAS PRONTAS",
            .en: "QUICK PALETTES",
            .es: "PALETAS RÁPIDAS"
        ],
        "palette.surface_hierarchy": [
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
        "palette.cat.brand": [
            .ptBR: "Marca & Destaque",
            .en: "Brand & Accent",
            .es: "Marca y Acento"
        ],
        "palette.cat.surface": [
            .ptBR: "Hierarquia de Superfícies",
            .en: "Surface Hierarchy",
            .es: "Jerarquía de Superficies"
        ],
        "palette.cat.semantic": [
            .ptBR: "Semânticos",
            .en: "Semantic",
            .es: "Semánticos"
        ],
        "palette.cat.typography": [
            .ptBR: "Tipografia",
            .en: "Typography",
            .es: "Tipografía"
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
        "role.category.semantic": [
            .ptBR: "Semânticos",
            .en: "Semantic",
            .es: "Semánticos"
        ],
        "map.use_location": [
            .ptBR: "Usar minha localização",
            .en: "Use my location",
            .es: "Usar mi ubicación"
        ],
        "map.location.permission_error": [
            .ptBR: "A localização está desativada ou não foi autorizada. Verifique os Serviços de Localização nos Ajustes do Sistema.",
            .en: "Location is disabled or permission was denied. Check Location Services in System Settings.",
            .es: "La ubicación está desactivada o no se ha autorizado. Comprueba los Servicios de localización en Ajustes del Sistema."
        ],
        "map.location.error": [
            .ptBR: "Não foi possível obter sua localização. Tente novamente.",
            .en: "Could not determine your location. Please try again.",
            .es: "No se pudo obtener tu ubicación. Inténtalo de nuevo."
        ],
        "map.location.requesting": [
            .ptBR: "Localização do SO: Solicitando...",
            .en: "OS Location: Requesting...",
            .es: "Ubicación del SO: Solicitando..."
        ],
        "map.location.active": [
            .ptBR: "Localização do SO: Ativa",
            .en: "OS Location: Active",
            .es: "Ubicación del SO: Activa"
        ],
        "map.location.denied": [
            .ptBR: "Localização do SO: Negada (Padrão)",
            .en: "OS Location: Denied (Fallback)",
            .es: "Ubicación del SO: Denegada (Respaldo)"
        ],
        "map.location.pending": [
            .ptBR: "Localização do SO: Pendente",
            .en: "OS Location: Pending",
            .es: "Ubicación del SO: Pendiente"
        ],
        "map.location.unavailable": [
            .ptBR: "Localização do SO: Indisponível",
            .en: "OS Location: Unavailable",
            .es: "Ubicación del SO: No disponible"
        ],
        "map.location.coords": [
            .ptBR: "Localização do SO: %.4f, %.4f",
            .en: "OS Location: %.4f, %.4f",
            .es: "Ubicación del SO: %.4f, %.4f"
        ],
        "map.loc.requesting": [
            .ptBR: "Localização do SO: Solicitando...",
            .en: "OS Location: Requesting...",
            .es: "Ubicación del SO: Solicitando..."
        ],
        "map.loc.active": [
            .ptBR: "Localização do SO: Ativa",
            .en: "OS Location: Active",
            .es: "Ubicación del SO: Activa"
        ],
        "map.loc.denied": [
            .ptBR: "Localização do SO: Negada (Padrão)",
            .en: "OS Location: Denied (Fallback)",
            .es: "Ubicación del SO: Denegada (Respaldo)"
        ],
        "map.loc.pending": [
            .ptBR: "Localização do SO: Pendente",
            .en: "OS Location: Pending",
            .es: "Ubicación del SO: Pendiente"
        ],
        "map.loc.unavailable": [
            .ptBR: "Localização do SO: Indisponível",
            .en: "OS Location: Unavailable",
            .es: "Ubicación del SO: No disponible"
        ],
        "map.loc.coords": [
            .ptBR: "Localização do SO: %.4f, %.4f",
            .en: "OS Location: %.4f, %.4f",
            .es: "Ubicación del SO: %.4f, %.4f"
        ],
        "map.custom_pin": [
            .ptBR: "Localização Personalizada",
            .en: "Custom Location",
            .es: "Ubicación Personalizada"
        ],
        "map.style": [
            .ptBR: "Estilo",
            .en: "Style",
            .es: "Estilo"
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
        "map.toggle.on": [
            .ptBR: "Ativado",
            .en: "On",
            .es: "Activado"
        ],
        "map.toggle.off": [
            .ptBR: "Desativado",
            .en: "Off",
            .es: "Desactivado"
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
        "typography.title": [
            .ptBR: "Teste de Tipografia & Cor Primary",
            .en: "Typography & Primary Color Test",
            .es: "Prueba de Tipografía y Color Primary"
        ],
        "typography.sample": [
            .ptBR: "Arraste a fonte aqui",
            .en: "Drag your customized font here",
            .es: "Arrastra la fuente aquí"
        ],
        "typography.size": [
            .ptBR: "Tamanho",
            .en: "Size",
            .es: "Tamaño"
        ],
        "icon.studio.title": [
            .ptBR: "Estúdio de Ícones iOS",
            .en: "iOS App Icon Studio",
            .es: "Estudio de Íconos iOS"
        ],
        "icon.studio.subtitle": [
            .ptBR: "Gere variantes Original, Dark e Tinted em 1024×1024 px",
            .en: "Generate Original, Dark and Tinted variants at 1024×1024 px",
            .es: "Genera variantes Original, Dark y Tinted en 1024×1024 px"
        ],
        "icon.processing": [
            .ptBR: "Gerando variantes do ícone…",
            .en: "Generating icon variants…",
            .es: "Generando variantes del ícono…"
        ],
        "icon.dropzone.title": [
            .ptBR: "Arraste seu ícone PNG de 1024×1024 px aqui",
            .en: "Drop your 1024×1024 px PNG icon here",
            .es: "Arrastra tu ícono PNG de 1024×1024 px aquí"
        ],
        "icon.dropzone.requirements": [
            .ptBR: "Requisito obrigatório: formato PNG, resolução exata de 1024×1024 px e perfil sRGB",
            .en: "Required: PNG format, exact 1024×1024 px resolution, and sRGB color profile",
            .es: "Requerido: formato PNG, resolución exacta de 1024×1024 px y perfil de color sRGB"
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
        "icon.select_png": [
            .ptBR: "Selecionar Arquivo PNG",
            .en: "Select PNG File",
            .es: "Seleccionar Archivo PNG"
        ],
        "icon.select_file": [
            .ptBR: "Selecionar Arquivo PNG",
            .en: "Select PNG File",
            .es: "Seleccionar Archivo PNG"
        ],
        "icon.tint.label": [
            .ptBR: "Cor Tinted:",
            .en: "Tinted Color:",
            .es: "Color Tinted:"
        ],
        "icon.tint_label": [
            .ptBR: "Cor Tinted:",
            .en: "Tinted Color:",
            .es: "Color Tinted:"
        ],
        "icon.variant.original": [
            .ptBR: "Original (1024×1024)",
            .en: "Original (1024×1024)",
            .es: "Original (1024×1024)"
        ],
        "icon.variant.dark": [
            .ptBR: "Dark (tons adaptados para fundo escuro)",
            .en: "Dark (tones adjusted for dark surfaces)",
            .es: "Dark (tonos adaptados a fondos oscuros)"
        ],
        "icon.variant.dark.subtitle": [
            .ptBR: "Contraste elevado sem áreas brancas ofuscantes",
            .en: "Contrast lifted without glaring white areas",
            .es: "Contraste mejorado sin áreas blancas deslumbrantes"
        ],
        "icon.variant.tinted": [
            .ptBR: "Tinted (escala de cinza com contraste)",
            .en: "Tinted (grayscale with tonal contrast)",
            .es: "Tinted (escala de grises con contraste tonal)"
        ],
        "icon.variant.tinted.subtitle": [
            .ptBR: "Tons de cinza com silhueta e planos distintos",
            .en: "Grayscale tones with distinct silhouette and planes",
            .es: "Tonos de gris con silueta y planos diferenciados"
        ],
        "icon.export_png": [
            .ptBR: "Salvar PNG",
            .en: "Save PNG",
            .es: "Guardar PNG"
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
            .ptBR: "Biblioteca de Animações & Transições",
            .en: "Animations & Transitions Library",
            .es: "Biblioteca de Animaciones y Transiciones"
        ],
        "animations.tab.animations": [
            .ptBR: "Animações",
            .en: "Animations",
            .es: "Animaciones"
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
            .ptBR: "Metal GPU, SpriteKit Physics, Core Animation, RealityKit 3D e SwiftUI Canvas",
            .en: "Metal GPU, SpriteKit Physics, Core Animation, RealityKit 3D & SwiftUI Canvas",
            .es: "Metal GPU, SpriteKit Physics, Core Animation, RealityKit 3D y SwiftUI Canvas"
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
        "transitions.cat.native": [
            .ptBR: "SwiftUI Nativo",
            .en: "SwiftUI Native",
            .es: "SwiftUI Nativo"
        ],
        "transitions.cat.perspective3d": [
            .ptBR: "Perspectiva 3D",
            .en: "3D Perspective",
            .es: "Perspectiva 3D"
        ],
        "transitions.cat.geometric": [
            .ptBR: "Geométricas",
            .en: "Geometric",
            .es: "Geométricas"
        ],
        "transitions.cat.physics": [
            .ptBR: "Física & Portal",
            .en: "Physics & Portal",
            .es: "Física y Portal"
        ],
        "transitions.badge.swiftui": [
            .ptBR: "SwiftUI",
            .en: "SwiftUI",
            .es: "SwiftUI"
        ],
        "transitions.badge.transform3d": [
            .ptBR: "Transformação 3D",
            .en: "3D Transform",
            .es: "Transformación 3D"
        ],
        "transitions.badge.geometry": [
            .ptBR: "Geometria",
            .en: "Geometry",
            .es: "Geometría"
        ],
        "transitions.badge.physics": [
            .ptBR: "Física & Portal",
            .en: "Physics & Portal",
            .es: "Física y Portal"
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
        "transitions.catalog_title": [
            .ptBR: "Biblioteca de Transições (30)",
            .en: "Transitions Library (30)",
            .es: "Biblioteca de Transiciones (30)"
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
        "transitions.motion.fade": [
            .ptBR: "Fade",
            .en: "Fade",
            .es: "Fundido"
        ],
        "transitions.motion.slide": [
            .ptBR: "Deslize",
            .en: "Slide",
            .es: "Desplazamiento"
        ],
        "transitions.motion.scale": [
            .ptBR: "Escala e Fade",
            .en: "Scale & Fade",
            .es: "Escala y Fundido"
        ],
        "transitions.motion.blur": [
            .ptBR: "Revelação com Desfoque",
            .en: "Blur Reveal",
            .es: "Revelación con Desenfoque"
        ],
        "transitions.motion.push": [
            .ptBR: "Push",
            .en: "Push",
            .es: "Empuje"
        ],
        "transitions.motion.asymmetric": [
            .ptBR: "Assimétrica",
            .en: "Asymmetric",
            .es: "Asimétrica"
        ],
        "transitions.motion.offset": [
            .ptBR: "Deslocamento de Profundidade",
            .en: "Depth Offset",
            .es: "Desplazamiento de Profundidad"
        ],
        "transitions.motion.pop": [
            .ptBR: "Pop com Mola",
            .en: "Spring Pop",
            .es: "Pop con Resorte"
        ],
        "transitions.motion.cube3D": [
            .ptBR: "Cubo 3D",
            .en: "3D Cube",
            .es: "Cubo 3D"
        ],
        "transitions.motion.flip3D": [
            .ptBR: "Giro 3D",
            .en: "3D Flip",
            .es: "Giro 3D"
        ],
        "transitions.motion.carousel3D": [
            .ptBR: "Carrossel 3D",
            .en: "3D Carousel",
            .es: "Carrusel 3D"
        ],
        "transitions.motion.natGeoFold": [
            .ptBR: "Dobra NatGeo",
            .en: "NatGeo Fold",
            .es: "Pliegue NatGeo"
        ],
        "transitions.motion.doorsSplit": [
            .ptBR: "Portas Divididas",
            .en: "Doors Split",
            .es: "Puertas Divididas"
        ],
        "transitions.motion.cardsDeck": [
            .ptBR: "Baralho de Cartas",
            .en: "Cards Deck",
            .es: "Mazo de Cartas"
        ],
        "transitions.motion.turnPage": [
            .ptBR: "Virar Página",
            .en: "Page Turn",
            .es: "Pasar Página"
        ],
        "transitions.motion.portalZoom": [
            .ptBR: "Zoom Portal",
            .en: "Portal Zoom",
            .es: "Zoom Portal"
        ],
        "transitions.motion.panTilt": [
            .ptBR: "Pan e Inclinação",
            .en: "Pan Tilt",
            .es: "Panorámica e Inclinación"
        ],
        "transitions.motion.crossZoom": [
            .ptBR: "Zoom Cruzado",
            .en: "Cross Zoom",
            .es: "Zoom Cruzado"
        ],
        "transitions.motion.bounceDrop": [
            .ptBR: "Queda com Rebote",
            .en: "Bounce Drop",
            .es: "Caída con Rebote"
        ],
        "transitions.motion.shrinkDismiss": [
            .ptBR: "Recuo ao Fechar",
            .en: "Shrink Dismiss",
            .es: "Reducción al Cerrar"
        ],
        "transitions.motion.explodeScatter": [
            .ptBR: "Explosão",
            .en: "Explode",
            .es: "Explosión"
        ],
        "transitions.motion.irisCircle": [
            .ptBR: "Revelação Íris",
            .en: "Iris Reveal",
            .es: "Revelación Iris"
        ],
        "transitions.motion.louverBlinds": [
            .ptBR: "Persiana Veneziana",
            .en: "Louver Blinds",
            .es: "Persiana de Lamas"
        ],
        "transitions.motion.accordionFold": [
            .ptBR: "Dobra Sanfonada",
            .en: "Accordion Fold",
            .es: "Pliegue en Acordeón"
        ],
        "transitions.motion.gravityDrop": [
            .ptBR: "Queda Gravitacional",
            .en: "Gravity Drop",
            .es: "Caída Gravitacional"
        ],
        "transitions.motion.magneticSnap": [
            .ptBR: "Encaixe Magnético",
            .en: "Magnetic Snap",
            .es: "Ajuste Magnético"
        ],
        "transitions.motion.curtainRise": [
            .ptBR: "Cortina Ascendente",
            .en: "Curtain Rise",
            .es: "Cortina Ascendente"
        ],
        "transitions.motion.prismSkew": [
            .ptBR: "Inclinação Prisma",
            .en: "Prism Skew",
            .es: "Inclinación Prisma"
        ],
        "transitions.motion.depthStack": [
            .ptBR: "Pilha em Profundidade",
            .en: "Depth Stack",
            .es: "Pila en Profundidad"
        ],
        "transitions.motion.liquidRipple": [
            .ptBR: "Ondulação Líquida",
            .en: "Liquid Ripple",
            .es: "Ondulación Líquida"
        ],
        "transitions.preset.1.title": [
            .ptBR: "Fade Suave",
            .en: "Soft Fade",
            .es: "Fundido Suave"
        ],
        "transitions.preset.1.subtitle": [
            .ptBR: "Entrada e saída discretas com opacidade",
            .en: "Subtle entry and exit with opacity",
            .es: "Entrada y salida sutiles con opacidad"
        ],
        "transitions.preset.2.title": [
            .ptBR: "Deslize Direcional",
            .en: "Directional Slide",
            .es: "Desplazamiento Direccional"
        ],
        "transitions.preset.2.subtitle": [
            .ptBR: "Deslocamento lateral com continuidade",
            .en: "Lateral movement with visual continuity",
            .es: "Desplazamiento lateral con continuidad"
        ],
        "transitions.preset.3.title": [
            .ptBR: "Escala e Fade",
            .en: "Scale & Fade",
            .es: "Escala y Fundido"
        ],
        "transitions.preset.3.subtitle": [
            .ptBR: "Aproximação suave com variação de opacidade",
            .en: "Smooth zoom with paired opacity shift",
            .es: "Acercamiento suave con variación de opacidad"
        ],
        "transitions.preset.4.title": [
            .ptBR: "Revelação com Desfoque",
            .en: "Blur Reveal",
            .es: "Revelación con Desenfoque"
        ],
        "transitions.preset.4.subtitle": [
            .ptBR: "Desfoque progressivo com troca de conteúdo",
            .en: "Progressive blur across content transition",
            .es: "Desenfoque progresivo al cambiar contenido"
        ],
        "transitions.preset.5.title": [
            .ptBR: "Navegação Push",
            .en: "Push Navigation",
            .es: "Navegación Push"
        ],
        "transitions.preset.5.subtitle": [
            .ptBR: "Transição de navegação com sensação de profundidade",
            .en: "Navigation transition with spatial depth",
            .es: "Transición de navegación con sensación de profundidad"
        ],
        "transitions.preset.6.title": [
            .ptBR: "Movimento Assimétrico",
            .en: "Asymmetric Motion",
            .es: "Movimiento Asimétrico"
        ],
        "transitions.preset.6.subtitle": [
            .ptBR: "Movimentos diferentes para entrada e saída",
            .en: "Distinct trajectories for insertion and removal",
            .es: "Movimientos distintos para entrada y salida"
        ],
        "transitions.preset.7.title": [
            .ptBR: "Deslocamento de Profundidade",
            .en: "Depth Offset",
            .es: "Desplazamiento de Profundidad"
        ],
        "transitions.preset.7.subtitle": [
            .ptBR: "Elevação vertical com fade sincronizado",
            .en: "Vertical lift synchronized with fade",
            .es: "Elevación vertical con fundido sincronizado"
        ],
        "transitions.preset.8.title": [
            .ptBR: "Pop com Mola",
            .en: "Spring Pop",
            .es: "Pop con Resorte"
        ],
        "transitions.preset.8.subtitle": [
            .ptBR: "Expansão elástica com presença visual",
            .en: "Elastic expansion with strong visual presence",
            .es: "Expansión elástica con presencia visual"
        ],
        "transitions.preset.9.title": [
            .ptBR: "Rotação de Cubo 3D",
            .en: "3D Cube Rotation",
            .es: "Rotación de Cubo 3D"
        ],
        "transitions.preset.9.subtitle": [
            .ptBR: "Rotação cúbica em 90° com perspectiva lateral",
            .en: "90° cube rotation with lateral perspective",
            .es: "Rotación cúbica de 90° con perspectiva lateral"
        ],
        "transitions.preset.10.title": [
            .ptBR: "Giro de Cartão 3D",
            .en: "3D Card Flip",
            .es: "Giro de Tarjeta 3D"
        ],
        "transitions.preset.10.subtitle": [
            .ptBR: "Giro espacial no eixo Y com profundidade",
            .en: "Spatial Y-axis flip with depth",
            .es: "Giro espacial en el eje Y con profundidad"
        ],
        "transitions.preset.11.title": [
            .ptBR: "Carrossel Orbital 3D",
            .en: "3D Orbital Carousel",
            .es: "Carrusel Orbital 3D"
        ],
        "transitions.preset.11.subtitle": [
            .ptBR: "Entrada em arco tridimensional estilo carrossel",
            .en: "3D arc entry in carousel style",
            .es: "Entrada en arco tridimensional tipo carrusel"
        ],
        "transitions.preset.12.title": [
            .ptBR: "Dobra em Perspectiva NatGeo",
            .en: "NatGeo Perspective Fold",
            .es: "Pliegue en Perspectiva NatGeo"
        ],
        "transitions.preset.12.subtitle": [
            .ptBR: "Dobra lateral com recuo espacial de fundo",
            .en: "Side fold with background depth recession",
            .es: "Pliegue lateral con retroceso espacial de fondo"
        ],
        "transitions.preset.13.title": [
            .ptBR: "Virada de Página",
            .en: "Book Page Turn",
            .es: "Paso de Página"
        ],
        "transitions.preset.13.subtitle": [
            .ptBR: "Virada de página ancorada na borda esquerda",
            .en: "Page turn anchored along the leading edge",
            .es: "Paso de página anclado en el borde izquierdo"
        ],
        "transitions.preset.14.title": [
            .ptBR: "Balanço Pan e Inclinação",
            .en: "Pan & Tilt Swing",
            .es: "Balanceo Pan e Inclinación"
        ],
        "transitions.preset.14.subtitle": [
            .ptBR: "Inclinação angular com trajetória curva",
            .en: "Angular tilt along a curved path",
            .es: "Inclinación angular con trayectoria curva"
        ],
        "transitions.preset.15.title": [
            .ptBR: "Inclinação Triaxial Prisma",
            .en: "Prism Triaxial Skew",
            .es: "Inclinación Triaxial Prisma"
        ],
        "transitions.preset.15.subtitle": [
            .ptBR: "Rotação composta em três eixos espaciais",
            .en: "Compound rotation across three spatial axes",
            .es: "Rotación compuesta en tres ejes espaciales"
        ],
        "transitions.preset.16.title": [
            .ptBR: "Pilha de Cartões em Profundidade",
            .en: "Depth Card Stack",
            .es: "Pila de Tarjetas en Profundidad"
        ],
        "transitions.preset.16.subtitle": [
            .ptBR: "Empilhamento com recuo em profundidade Z",
            .en: "Card stacking with Z-axis depth recession",
            .es: "Apilamiento con retroceso en profundidad Z"
        ],
        "transitions.preset.17.title": [
            .ptBR: "Revelação em Portas Divididas",
            .en: "Split Doors Reveal",
            .es: "Revelación en Puertas Divididas"
        ],
        "transitions.preset.17.subtitle": [
            .ptBR: "Abertura bilateral estilo portas deslizantes",
            .en: "Bilateral opening like sliding doors",
            .es: "Apertura bilateral tipo puertas corredizas"
        ],
        "transitions.preset.18.title": [
            .ptBR: "Deslize em Baralho",
            .en: "Cards Deck Slide",
            .es: "Deslizamiento en Mazo"
        ],
        "transitions.preset.18.subtitle": [
            .ptBR: "Cartão sobreposto com inclinação de baralho",
            .en: "Layered card slide with deck tilt",
            .es: "Tarjeta superpuesta con inclinación de mazo"
        ],
        "transitions.preset.19.title": [
            .ptBR: "Abertura Circular de Íris",
            .en: "Circular Iris Aperture",
            .es: "Apertura Circular de Iris"
        ],
        "transitions.preset.19.subtitle": [
            .ptBR: "Abertura radial estilo diafragma de câmera",
            .en: "Radial opening like a camera iris",
            .es: "Apertura radial tipo diafragma de cámara"
        ],
        "transitions.preset.20.title": [
            .ptBR: "Giro de Persiana Veneziana",
            .en: "Venetian Louver Flip",
            .es: "Giro de Persiana Veneciana"
        ],
        "transitions.preset.20.subtitle": [
            .ptBR: "Basculamento horizontal estilo persiana 3D",
            .en: "Horizontal 3D louver-style tilt",
            .es: "Basculación horizontal tipo persiana 3D"
        ],
        "transitions.preset.21.title": [
            .ptBR: "Compressão em Acordeão",
            .en: "Accordion Compress",
            .es: "Compresión en Acordeón"
        ],
        "transitions.preset.21.subtitle": [
            .ptBR: "Expansão sanfonada horizontal sincronizada",
            .en: "Synchronized horizontal accordion expansion",
            .es: "Expansión horizontal en acordeón sincronizada"
        ],
        "transitions.preset.22.title": [
            .ptBR: "Subida de Cortina Vertical",
            .en: "Vertical Curtain Rise",
            .es: "Subida de Cortina Vertical"
        ],
        "transitions.preset.22.subtitle": [
            .ptBR: "Revelação ascendente com máscara contínua",
            .en: "Upward reveal with a continuous mask",
            .es: "Revelación ascendente con máscara continua"
        ],
        "transitions.preset.23.title": [
            .ptBR: "Dobra de Zoom Portal",
            .en: "Portal Zoom Warp",
            .es: "Pliegue de Zoom Portal"
        ],
        "transitions.preset.23.subtitle": [
            .ptBR: "Imersão contínua através do plano central",
            .en: "Continuous immersion through the center plane",
            .es: "Inmersión continua a través del plano central"
        ],
        "transitions.preset.24.title": [
            .ptBR: "Desfoque de Zoom Cruzado",
            .en: "Cross Zoom Blur",
            .es: "Desenfoque de Zoom Cruzado"
        ],
        "transitions.preset.24.subtitle": [
            .ptBR: "Transição cruzada de escala com desfoque óptico",
            .en: "Cross-scaled transition with optical blur",
            .es: "Transición cruzada de escala con desenfoque óptico"
        ],
        "transitions.preset.25.title": [
            .ptBR: "Mola de Queda com Rebote",
            .en: "Bounce Drop Spring",
            .es: "Resorte de Caída con Rebote"
        ],
        "transitions.preset.25.subtitle": [
            .ptBR: "Queda vertical com rebote elástico amortecido",
            .en: "Vertical drop with damped spring bounce",
            .es: "Caída vertical con rebote elástico amortiguado"
        ],
        "transitions.preset.26.title": [
            .ptBR: "Recuo de Modal ao Fechar",
            .en: "Modal Shrink Dismiss",
            .es: "Reducción de Modal al Cerrar"
        ],
        "transitions.preset.26.subtitle": [
            .ptBR: "Recuo suave de modal para plano posterior",
            .en: "Smooth modal recess into the background plane",
            .es: "Retroceso suave del modal al plano posterior"
        ],
        "transitions.preset.27.title": [
            .ptBR: "Explosão de Dispersão",
            .en: "Explode Scatter Burst",
            .es: "Explosión de Dispersión"
        ],
        "transitions.preset.27.subtitle": [
            .ptBR: "Expansão radial com dispersão luminosa",
            .en: "Radial expansion with luminous scatter",
            .es: "Expansión radial con dispersión luminosa"
        ],
        "transitions.preset.28.title": [
            .ptBR: "Queda de Pêndulo Gravitacional",
            .en: "Gravity Pendulum Drop",
            .es: "Caída de Péndulo Gravitacional"
        ],
        "transitions.preset.28.subtitle": [
            .ptBR: "Queda gravitacional com inclinação inercial",
            .en: "Gravity drop with inertial tilt",
            .es: "Caída gravitacional con inclinación inercial"
        ],
        "transitions.preset.29.title": [
            .ptBR: "Encaixe Magnético no Canto",
            .en: "Magnetic Corner Snap",
            .es: "Ajuste Magnético en Esquina"
        ],
        "transitions.preset.29.subtitle": [
            .ptBR: "Atração diagonal com encaixe magnético",
            .en: "Diagonal pull with magnetic snap",
            .es: "Atracción diagonal con ajuste magnético"
        ],
        "transitions.preset.30.title": [
            .ptBR: "Expansão de Ondulação Líquida",
            .en: "Liquid Ripple Expand",
            .es: "Expansión de Ondulación Líquida"
        ],
        "transitions.preset.30.subtitle": [
            .ptBR: "Ondulação circular com nitidez progressiva",
            .en: "Circular ripple with progressive clarity",
            .es: "Ondulación circular con nitidez progresiva"
        ],
        "transitions.preset.31.title": [
            .ptBR: "Entrada de Notificação",
            .en: "Notification Entrance",
            .es: "Entrada de Notificación"
        ],
        "transitions.preset.31.subtitle": [
            .ptBR: "Aviso entra discretamente pelo topo e desaparece suavemente",
            .en: "A notice enters subtly from above and fades away",
            .es: "Un aviso entra suavemente desde arriba y se desvanece"
        ],
        "transitions.preset.32.title": [
            .ptBR: "Ações Contextuais",
            .en: "Contextual Actions",
            .es: "Acciones Contextuales"
        ],
        "transitions.preset.32.subtitle": [
            .ptBR: "Ações aparecem a partir da borda inferior com escala sutil",
            .en: "Actions appear from the bottom edge with a subtle scale",
            .es: "Las acciones aparecen desde el borde inferior con una escala sutil"
        ],
        "motion.sync": [
            .ptBR: "Sincronizando arquivos",
            .en: "Syncing files",
            .es: "Sincronizando archivos"
        ],
        "motion.processing": [
            .ptBR: "Processando",
            .en: "Processing",
            .es: "Procesando"
        ],
        "motion.completed": [
            .ptBR: "Concluído",
            .en: "Completed",
            .es: "Completado"
        ],
        "motion.details": [
            .ptBR: "Detalhes da tarefa",
            .en: "Task details",
            .es: "Detalles de la tarea"
        ],
        "motion.details_body": [
            .ptBR: "Confira as informações antes de continuar.",
            .en: "Review the information before continuing.",
            .es: "Revisa la información antes de continuar."
        ],
        "motion.save": [
            .ptBR: "Salvar para depois",
            .en: "Save for later",
            .es: "Guardar para después"
        ],
        "motion.saved": [
            .ptBR: "Salvo para depois",
            .en: "Saved for later",
            .es: "Guardado para después"
        ],
        "motion.save_hint": [
            .ptBR: "Toque para alterar",
            .en: "Tap to change",
            .es: "Toca para cambiar"
        ],
        "micro.code_title": [
            .ptBR: "Código SwiftUI — Micro-Interação",
            .en: "SwiftUI Code — Micro-Interaction",
            .es: "Código SwiftUI — Microinteracción"
        ],
        "micro.code_subtitle": [
            .ptBR: "Motor %@ • Pronta para copiar",
            .en: "%@ engine • Ready to copy",
            .es: "Motor %@ • Lista para copiar"
        ],
        "micro.copy_code": [
            .ptBR: "Copiar Código SwiftUI",
            .en: "Copy SwiftUI Code",
            .es: "Copiar Código SwiftUI"
        ],
        "micro.toast_copied": [
            .ptBR: "Código SwiftUI da micro-interação copiado",
            .en: "SwiftUI micro-interaction code copied",
            .es: "Código SwiftUI de la microinteracción copiado"
        ],
        "micro.simulator_title": [
            .ptBR: "Simulador iPhone 18",
            .en: "iPhone 18 Simulator",
            .es: "Simulador iPhone 18"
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
            .ptBR: "Toque no componente ou use o botão abaixo",
            .en: "Tap the component or use the button below",
            .es: "Toca el componente o usa el botón de abajo"
        ],
        "micro.reset_state": [
            .ptBR: "Resetar Estado",
            .en: "Reset State",
            .es: "Restablecer Estado"
        ],
        "micro.trigger": [
            .ptBR: "Disparar Micro-Interação",
            .en: "Trigger Micro-Interaction",
            .es: "Disparar Microinteracción"
        ],
        "micro.trigger_action": [
            .ptBR: "Disparar Micro-Interação",
            .en: "Trigger Micro-Interaction",
            .es: "Activar Micro-Interacción"
        ],
        "micro.catalog_title": [
            .ptBR: "Biblioteca de Microinterações (62)",
            .en: "Micro-Interaction Library (62)",
            .es: "Biblioteca de Microinteracciones (62)"
        ],
        "micro.catalog_subtitle": [
            .ptBR: "Componentes comerciais e Open-Source com Metal, RealityKit 3D e SpriteKit",
            .en: "Commercial and Open-Source components with Metal, RealityKit 3D and SpriteKit",
            .es: "Componentes comerciales y Open-Source con Metal, RealityKit 3D y SpriteKit"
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
            .ptBR: "Todas (62)",
            .en: "All (62)",
            .es: "Todas (62)"
        ],
        "micro.metal.liquid_pill": [
            .ptBR: "Refração Metal",
            .en: "Metal Refraction",
            .es: "Refracción Metal"
        ],
        "micro.metal.liquid_gpu": [
            .ptBR: "Vidro refrativo na GPU",
            .en: "Refractive glass on GPU",
            .es: "Vidrio refractivo en GPU"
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
            .ptBR: "Continuar",
            .en: "Continue",
            .es: "Continuar"
        ],
        "micro.sprite.physics": [
            .ptBR: "SpriteKit Physics",
            .en: "SpriteKit Physics",
            .es: "SpriteKit Physics"
        ],
        "micro.sprite.gravity_particles": [
            .ptBR: "Partículas com gravidade real",
            .en: "Particles with real gravity",
            .es: "Partículas con gravedad real"
        ],
        "micro.sprite.gravity_field": [
            .ptBR: "Campo Gravitacional",
            .en: "Gravity Field",
            .es: "Campo Gravitacional"
        ],
        "micro.sprite.repel_orbs": [
            .ptBR: "Clique na tela para repelir orbes",
            .en: "Click screen to repel orbs",
            .es: "Haz clic en la pantalla para repeler orbes"
        ],
        "micro.sheet.title": [
            .ptBR: "Painel translúcido",
            .en: "Translucent panel",
            .es: "Panel translúcido"
        ],
        "micro.sheet.expanded": [
            .ptBR: "Detent Expandido • Desfoque Multicamada",
            .en: "Expanded Detent • Multi-Layer Blur",
            .es: "Detent Expandido • Desenfoque Multicapa"
        ],
        "micro.sheet.tap_expand": [
            .ptBR: "Toque para expandir gaveta",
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
            .ptBR: "Sessão Focus Ativa",
            .en: "Focus Session Active",
            .es: "Sesión Focus Activa"
        ],
        "micro.island.paused": [
            .ptBR: "Timer em Pausa",
            .en: "Timer Paused",
            .es: "Temporizador en Pausa"
        ],
        "micro.island.remaining": [
            .ptBR: "24:59 restantes • Modo Não Perturbe",
            .en: "24:59 remaining • Do Not Disturb",
            .es: "24:59 restantes • Modo No Molestar"
        ],
        "micro.uber.arriving": [
            .ptBR: "Chegando em 2 min",
            .en: "Arriving in 2 min",
            .es: "Llegando en 2 min"
        ],
        "micro.uber.on_way": [
            .ptBR: "Motorista a caminho",
            .en: "Driver on the way",
            .es: "Conductor en camino"
        ],
        "micro.uber.message": [
            .ptBR: "Mensagem",
            .en: "Message",
            .es: "Mensaje"
        ],
        "micro.uber.share": [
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
        "micro.streak.15_days": [
            .ptBR: "15 Dias Seguidos!",
            .en: "15 Days in a Row!",
            .es: "¡15 Días Seguidos!"
        ],
        "micro.streak.14_days": [
            .ptBR: "14 Dias",
            .en: "14 Days",
            .es: "14 Días"
        ],
        "micro.streak.subtitle": [
            .ptBR: "Ofensiva diária mantida",
            .en: "Daily streak maintained",
            .es: "Racha diaria mantenida"
        ],
        "micro.cmd.create_token": [
            .ptBR: "Criar novo token...",
            .en: "Create new token...",
            .es: "Crear nuevo token..."
        ],
        "micro.cmd.quick_action": [
            .ptBR: "Buscar ação rápida",
            .en: "Search quick action",
            .es: "Buscar acción rápida"
        ],
        "micro.cmd.export_swiftui": [
            .ptBR: "Exportar SwiftUI",
            .en: "Export SwiftUI",
            .es: "Exportar SwiftUI"
        ],
        "micro.cmd.new_metal": [
            .ptBR: "Novo Preset Metal",
            .en: "New Metal Preset",
            .es: "Nuevo Preset Metal"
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
        "micro.refresh.updated": [
            .ptBR: "Feed Atualizado",
            .en: "Feed Updated",
            .es: "Feed Actualizado"
        ],
        "micro.refresh.pull": [
            .ptBR: "Puxe para atualizar",
            .en: "Pull to refresh",
            .es: "Desliza para actualizar"
        ],
        "micro.card.swipe": [
            .ptBR: "Deslizar Cartão",
            .en: "Swipe Card",
            .es: "Deslizar Tarjeta"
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
        "micro.vision.depth": [
            .ptBR: "Profundidade Refrativa",
            .en: "Refractive Depth",
            .es: "Profundidad Refractiva"
        ],
        "micro.vision.elevation": [
            .ptBR: "Elevação dinâmica com borda especular.",
            .en: "Dynamic elevation with specular rim.",
            .es: "Elevación dinámica con borde especular."
        ],
        "micro.celebrate.done": [
            .ptBR: "Concluído!",
            .en: "Completed!",
            .es: "¡Completado!"
        ],
        "micro.celebrate.cta": [
            .ptBR: "Celebrar",
            .en: "Celebrate",
            .es: "Celebrar"
        ],
        "micro.reality.drag_360": [
            .ptBR: "Arraste 360°",
            .en: "Drag 360°",
            .es: "Arrastra 360°"
        ],
        "micro.reality.unlocked_3d": [
            .ptBR: "Conquista Desbloqueada 3D",
            .en: "3D Achievement Unlocked",
            .es: "Logro Desbloqueado 3D"
        ],
        "micro.reality.spatial_orbit": [
            .ptBR: "Órbita Espacial Interativa",
            .en: "Interactive Spatial Orbit",
            .es: "Órbita Espacial Interactiva"
        ],
        "micro.strava.header": [
            .ptBR: "CORRIDA MATINAL",
            .en: "MORNING RUN",
            .es: "CARRERA MATUTINA"
        ],
        "micro.strava.time": [
            .ptBR: "TEMPO",
            .en: "TIME",
            .es: "TIEMPO"
        ],
        "micro.strava.elevation": [
            .ptBR: "ELEVAÇÃO",
            .en: "ELEVATION",
            .es: "ELEVACIÓN"
        ],
        "micro.strava.climb": [
            .ptBR: "Subida da Serra",
            .en: "Mountain Climb",
            .es: "Subida de Sierra"
        ],
        "micro.airbnb.guest_favorite": [
            .ptBR: "Preferido dos Hóspedes",
            .en: "Guest Favorite",
            .es: "Favorito de los Huéspedes"
        ],
        "micro.airbnb.listing": [
            .ptBR: "Loft Panorâmico • Ilhabela",
            .en: "Panoramic Loft • Ilhabela",
            .es: "Loft Panorámico • Ilhabela"
        ],
        "micro.airbnb.night": [
            .ptBR: "R$ 680 / noite",
            .en: "$135 / night",
            .es: "$135 / noche"
        ],
        "micro.airbnb.pin": [
            .ptBR: "R$ 680",
            .en: "$135",
            .es: "$135"
        ],
        "micro.netflix.top10": [
            .ptBR: "TOP 10 HOJE",
            .en: "TOP 10 TODAY",
            .es: "TOP 10 HOY"
        ],
        "micro.netflix.match": [
            .ptBR: "98% Relevante",
            .en: "98% Match",
            .es: "98% de Coincidencia"
        ],
        "micro.netflix.watching": [
            .ptBR: "Assistindo",
            .en: "Watching",
            .es: "Viendo"
        ],
        "micro.netflix.play": [
            .ptBR: "Assistir",
            .en: "Watch",
            .es: "Ver"
        ],
        "micro.lyrics.header": [
            .ptBR: "LETRA SINCRONIZADA",
            .en: "SYNCED LYRICS",
            .es: "LETRA SINCRONIZADA"
        ],
        "micro.lyrics.line1": [
            .ptBR: "Sentindo o pulso da cidade em neon",
            .en: "Feeling the neon pulse of the city",
            .es: "Sintiendo el pulso de la ciudad en neón"
        ],
        "micro.lyrics.line2": [
            .ptBR: "Luzes refletem no vidro líquido",
            .en: "Lights reflecting on liquid glass",
            .es: "Luces reflejadas en el vidrio líquido"
        ],
        "micro.lyrics.line3": [
            .ptBR: "Cada acorde desenha o horizonte",
            .en: "Every chord traces the horizon",
            .es: "Cada acorde dibuja el horizonte"
        ],
        "micro.shazam.found": [
            .ptBR: "Música Identificada!",
            .en: "Track Identified!",
            .es: "¡Música Identificada!"
        ],
        "micro.shazam.listening": [
            .ptBR: "Ouvindo espectro...",
            .en: "Listening to audio...",
            .es: "Escuchando espectro..."
        ],
        "micro.bumper.impulse": [
            .ptBR: "Impulso Físico!",
            .en: "Physics Impulse!",
            .es: "¡Impulso Físico!"
        ],
        "micro.bumper.collision": [
            .ptBR: "Colisão Elástica 1.0",
            .en: "Elastic Collision 1.0",
            .es: "Colisión Elástica 1.0"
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
        "micro.ripple.active": [
            .ptBR: "Onda Cáustica Ativa",
            .en: "Caustic Ripple Active",
            .es: "Onda Cáustica Activa"
        ],
        "micro.ripple.tap": [
            .ptBR: "Toque para Ondular GPU",
            .en: "Tap for GPU Ripple",
            .es: "Toca para Ondular GPU"
        ],
        "micro.onboarding.adaptive": [
            .ptBR: "Design System Adaptativo",
            .en: "Adaptive Design System",
            .es: "Sistema de Diseño Adaptativo"
        ],
        "micro.onboarding.desc": [
            .ptBR: "Transição fluida com curva elástica inspirada em LiquidSwipe.",
            .en: "Fluid transition with elastic curve inspired by LiquidSwipe.",
            .es: "Transición fluida con curva elástica inspirada en LiquidSwipe."
        ],
        "micro.flip.desc": [
            .ptBR: "Perspectiva 3D com rotação no eixo Y e sombra dinâmica.",
            .en: "3D perspective with Y-axis rotation and dynamic shadow.",
            .es: "Perspectiva 3D con rotación en eje Y y sombra dinámica."
        ],
        "micro.tab.home": [
            .ptBR: "Início",
            .en: "Home",
            .es: "Inicio"
        ],
        "micro.tab.trending": [
            .ptBR: "Em Alta",
            .en: "Trending",
            .es: "Tendencias"
        ],
        "micro.tab.alerts": [
            .ptBR: "Alertas",
            .en: "Alerts",
            .es: "Alertas"
        ],
        "micro.tab.profile": [
            .ptBR: "Perfil",
            .en: "Profile",
            .es: "Perfil"
        ],
        "micro.ticket.event": [
            .ptBR: "CONFERÊNCIA DE DESIGN",
            .en: "DESIGN CONFERENCE",
            .es: "CONFERENCIA DE DISEÑO"
        ],
        "micro.ticket.vip": [
            .ptBR: "Ingresso VIP • Setor A",
            .en: "VIP Pass • Section A",
            .es: "Pase VIP • Sector A"
        ],
        "micro.ticket.date_label": [
            .ptBR: "DATA",
            .en: "DATE",
            .es: "FECHA"
        ],
        "micro.ticket.date_value": [
            .ptBR: "14 OUT • 09:00",
            .en: "OCT 14 • 09:00",
            .es: "14 OCT • 09:00"
        ],
        "micro.ticket.code_label": [
            .ptBR: "CÓDIGO",
            .en: "CODE",
            .es: "CÓDIGO"
        ],
        "micro.hero.expanded": [
            .ptBR: "Hero Detalhe Expandido",
            .en: "Expanded Hero Detail",
            .es: "Detalle Hero Expandido"
        ],
        "micro.hero.thumb": [
            .ptBR: "Hero Miniatura",
            .en: "Hero Thumbnail",
            .es: "Miniatura Hero"
        ],
        "micro.explore": [
            .ptBR: "Explorar",
            .en: "Explore",
            .es: "Explorar"
        ],
        "micro.collection": [
            .ptBR: "Coleção",
            .en: "Collection",
            .es: "Colección"
        ],
        "mode.palette": [
            .ptBR: "Paleta",
            .en: "Palette",
            .es: "Paleta"
        ],
        "mode.palette.subtitle": [
            .ptBR: "Tokens Light/Dark e contraste OKLCH",
            .en: "Light/Dark tokens and OKLCH contrast",
            .es: "Tokens Light/Dark y contraste OKLCH"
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
            .ptBR: "Catálogo em tela cheia e transições",
            .en: "Full-screen catalog and transitions",
            .es: "Catálogo a pantalla completa y transiciones"
        ],
        "mode.micro": [
            .ptBR: "Micro-Interações",
            .en: "Micro-Interactions",
            .es: "Microinteracciones"
        ],
        "mode.micro.subtitle": [
            .ptBR: "Efeitos de vidro, partículas e 3D",
            .en: "Glass effects, particles & 3D",
            .es: "Efectos de vidrio, partículas y 3D"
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
        "surface.light_mode": [
            .ptBR: "MODO CLARO",
            .en: "LIGHT MODE",
            .es: "MODO CLARO"
        ],
        "surface.dark_mode": [
            .ptBR: "MODO ESCURO",
            .en: "DARK MODE",
            .es: "MODO OSCURO"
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
        "surface.oklch_label": [
            .ptBR: "Superfície OKLCH",
            .en: "OKLCH Surface",
            .es: "Superficie OKLCH"
        ],
        "surface.action": [
            .ptBR: "Ação",
            .en: "Action",
            .es: "Acción"
        ],
        "surface.ok": [
            .ptBR: "OK",
            .en: "OK",
            .es: "OK"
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
        "role.accent2": [
            .ptBR: "Destaque 2",
            .en: "Accent 2",
            .es: "Acento 2"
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
        "role.card": [
            .ptBR: "Cartão",
            .en: "Card",
            .es: "Tarjeta"
        ],
        "role.elevatedSurface": [
            .ptBR: "Superfície Elevada",
            .en: "Elevated Surface",
            .es: "Superficie Elevada"
        ],
        "role.success": [
            .ptBR: "Sucesso",
            .en: "Success",
            .es: "Éxito"
        ],
        "role.warning": [
            .ptBR: "Alerta",
            .en: "Warning",
            .es: "Advertencia"
        ],
        "role.error": [
            .ptBR: "Erro",
            .en: "Error",
            .es: "Error"
        ],
        "role.info": [
            .ptBR: "Informação",
            .en: "Info",
            .es: "Información"
        ],
        "role.overlay": [
            .ptBR: "Sobreposição",
            .en: "Overlay",
            .es: "Superposición"
        ],
        "role.textPrimary": [
            .ptBR: "Texto Primário",
            .en: "Text Primary",
            .es: "Texto Primario"
        ],
        "role.textSecondary": [
            .ptBR: "Texto Secundário",
            .en: "Text Secondary",
            .es: "Texto Secundario"
        ],
        "role.muted": [
            .ptBR: "Desativado",
            .en: "Muted",
            .es: "Desactivado"
        ],
        "role.border": [
            .ptBR: "Borda",
            .en: "Border",
            .es: "Borde"
        ],
        "micro.card.metal_refraction": [.ptBR: "Refração Metal", .en: "Metal Refraction", .es: "Refracción Metal"],
        "micro.card.metal_shader_desc": [.ptBR: "Shader FBM + borda especular", .en: "FBM shader + specular edge", .es: "Shader FBM + borde especular"],
        "micro.card.access_unlocked": [.ptBR: "ACESSO DESBLOQUEADO", .en: "ACCESS UNLOCKED", .es: "ACCESO DESBLOQUEADO"],
        "micro.card.tap_to_tilt": [.ptBR: "TOQUE PARA INCLINAR", .en: "TAP TO TILT", .es: "TOCA PARA INCLINAR"],
        "micro.card.gpu_rendered": [.ptBR: "Renderizado na GPU", .en: "GPU Rendered", .es: "Renderizado en GPU"],
        "micro.card.continue_glass": [.ptBR: "Continuar", .en: "Continue", .es: "Continuar"],
        "micro.card.xp_burst": [.ptBR: "+250 XP Físico!", .en: "+250 Physics XP!", .es: "+250 XP Físico!"],
        "micro.card.real_gravity": [.ptBR: "Partículas com gravidade real", .en: "Real-gravity particles", .es: "Partículas con gravedad real"],
        "micro.card.grav_field": [.ptBR: "Campo Gravitacional", .en: "Gravitational Field", .es: "Campo Gravitacional"],
        "micro.card.repel_orbs": [.ptBR: "Clique na tela para repelir orbes", .en: "Tap screen to repel orbs", .es: "Toca la pantalla para repeler orbes"],
        "micro.card.glass_panel": [.ptBR: "Painel translúcido", .en: "Translucent panel", .es: "Panel translúcido"],
        "micro.card.detent_expanded": [.ptBR: "Detent Expandido • Desfoque Multicamada", .en: "Expanded Detent • Multi-Layer Blur", .es: "Detent Expandido • Desenfoque Multicapa"],
        "micro.card.tap_expand_drawer": [.ptBR: "Toque para expandir gaveta", .en: "Tap to expand drawer", .es: "Toca para expandir el panel"],
        "micro.card.glow": [.ptBR: "Brilho", .en: "Glow", .es: "Brillo"],
        "micro.card.refraction": [.ptBR: "Refração", .en: "Refraction", .es: "Refracción"],
        "micro.card.shadow": [.ptBR: "Sombra", .en: "Shadow", .es: "Sombra"],
        "micro.card.focus_active": [.ptBR: "Sessão Focus Ativa", .en: "Focus Session Active", .es: "Sesión Focus Activa"],
        "micro.card.timer_paused": [.ptBR: "Timer em Pausa", .en: "Timer Paused", .es: "Temporizador en Pausa"],
        "micro.card.focus_remaining": [.ptBR: "24:59 restantes • Modo Não Perturbe", .en: "24:59 remaining • Do Not Disturb", .es: "24:59 restantes • No Molestar"],
        "micro.card.arriving_2m": [.ptBR: "Chegando em 2 min", .en: "Arriving in 2 min", .es: "Llegando en 2 min"],
        "micro.card.driver_way": [.ptBR: "Motorista a caminho", .en: "Driver on the way", .es: "Conductor en camino"],
        "micro.card.message": [.ptBR: "Mensagem", .en: "Message", .es: "Mensaje"],
        "micro.card.share": [.ptBR: "Compartilhar", .en: "Share", .es: "Compartir"],
        "micro.card.payment_approved": [.ptBR: "Pagamento Aprovado", .en: "Payment Approved", .es: "Pago Aprobado"],
        "micro.card.tap_to_pay": [.ptBR: "Aproxime para Pagar", .en: "Hold Near to Pay", .es: "Acerca para Pagar"],
        "micro.card.streak_15": [.ptBR: "15 Dias Seguidos!", .en: "15 Day Streak!", .es: "¡15 Días Seguidos!"],
        "micro.card.streak_14": [.ptBR: "14 Dias", .en: "14 Days", .es: "14 Días"],
        "micro.card.daily_streak": [.ptBR: "Ofensiva diária mantida", .en: "Daily streak maintained", .es: "Racha diaria mantenida"],
        "micro.card.new_token": [.ptBR: "Criar novo token...", .en: "Create new token...", .es: "Crear nuevo token..."],
        "micro.card.quick_action": [.ptBR: "Buscar ação rápida", .en: "Search quick action", .es: "Buscar acción rápida"],
        "micro.card.export_swiftui": [.ptBR: "Exportar SwiftUI", .en: "Export SwiftUI", .es: "Exportar SwiftUI"],
        "micro.card.new_metal_preset": [.ptBR: "Novo Preset Metal", .en: "New Metal Preset", .es: "Nuevo Preset Metal"],
        "micro.card.confirmed": [.ptBR: "Confirmado!", .en: "Confirmed!", .es: "¡Confirmado!"],
        "micro.card.slide_confirm": [.ptBR: "Deslize para confirmar", .en: "Slide to confirm", .es: "Desliza para confirmar"],
        "micro.card.feed_updated": [.ptBR: "Feed Atualizado", .en: "Feed Updated", .es: "Feed Actualizado"],
        "micro.card.pull_refresh": [.ptBR: "Puxe para atualizar", .en: "Pull to refresh", .es: "Desliza para actualizar"],
        "micro.card.day": [.ptBR: "Dia", .en: "Day", .es: "Día"],
        "micro.card.week": [.ptBR: "Semana", .en: "Week", .es: "Semana"],
        "micro.card.month": [.ptBR: "Mês", .en: "Month", .es: "Mes"],
        "micro.card.notification": [.ptBR: "Notificação", .en: "Notification", .es: "Notificación"],
        "micro.card.unlocked": [.ptBR: "Desbloqueado", .en: "Unlocked", .es: "Desbloqueado"],
        "micro.card.enter_pin": [.ptBR: "Digite o PIN", .en: "Enter PIN", .es: "Ingresa el PIN"],
        "micro.card.installed": [.ptBR: "Instalado", .en: "Installed", .es: "Instalado"],
        "micro.card.get_app": [.ptBR: "Obter App", .en: "Get App", .es: "Obtener App"],
        "micro.card.refractive_depth": [.ptBR: "Profundidade Refrativa", .en: "Refractive Depth", .es: "Profundidad Refractiva"],
        "micro.card.specular_elev": [.ptBR: "Elevação dinâmica com borda especular.", .en: "Dynamic elevation with specular edge.", .es: "Elevación dinámica con borde especular."],
        "micro.card.completed": [.ptBR: "Concluído!", .en: "Completed!", .es: "¡Completado!"],
        "micro.card.celebrate": [.ptBR: "Celebrar", .en: "Celebrate", .es: "Celebrar"],
        "micro.card.drag_360": [.ptBR: "Arraste 360°", .en: "Drag 360°", .es: "Arrastra 360°"],
        "micro.card.achievement_3d": [.ptBR: "Conquista Desbloqueada 3D", .en: "3D Achievement Unlocked", .es: "Logro 3D Desbloqueado"],
        "micro.card.spatial_orbit": [.ptBR: "Órbita Espacial Interativa", .en: "Interactive Spatial Orbit", .es: "Órbita Espacial Interactiva"],
        "micro.card.morning_run": [.ptBR: "CORRIDA MATINAL", .en: "MORNING RUN", .es: "CARRERA MATUTINA"],
        "micro.card.time": [.ptBR: "TEMPO", .en: "TIME", .es: "TIEMPO"],
        "micro.card.elevation": [.ptBR: "ELEVAÇÃO", .en: "ELEVATION", .es: "ELEVACIÓN"],
        "micro.card.hill_climb": [.ptBR: "Subida Serra", .en: "Hill Climb", .es: "Subida Sierra"],
        "micro.card.guest_favorite": [.ptBR: "Preferido dos Hóspedes", .en: "Guest Favorite", .es: "Favorito de Huéspedes"],
        "micro.card.loft_night": [.ptBR: "$140 / night • ★ 4.98", .en: "$140 / night • ★ 4.98", .es: "$140 / noche • ★ 4.98"],
        "micro.card.top_today": [.ptBR: "TOP 10 HOJE", .en: "TOP 10 TODAY", .es: "TOP 10 HOY"],
        "micro.card.match_score": [.ptBR: "98% Relevante", .en: "98% Match", .es: "98% Coincidencia"],
        "micro.card.watching": [.ptBR: "Assistindo", .en: "Watching", .es: "Viendo"],
        "micro.card.watch": [.ptBR: "Assistir", .en: "Watch", .es: "Ver"],
        "micro.card.synced_lyrics": [.ptBR: "LETRA SINCRONIZADA", .en: "SYNCED LYRICS", .es: "LETRA SINCRONIZADA"],
        "micro.card.lyric_1": [.ptBR: "Sentindo o pulso da cidade em neon", .en: "Feeling the neon pulse of the city", .es: "Sintiendo el pulso neón de la ciudad"],
        "micro.card.lyric_2": [.ptBR: "Luzes refletem no vidro líquido", .en: "Lights reflect on liquid glass", .es: "Las luces se reflejan en vidrio líquido"],
        "micro.card.lyric_3": [.ptBR: "Cada acorde desenha o horizonte", .en: "Every chord draws the horizon", .es: "Cada acorde dibuja el horizonte"],
        "micro.card.song_identified": [.ptBR: "Música Identificada!", .en: "Song Identified!", .es: "¡Canción Identificada!"],
        "micro.card.listening_spectrum": [.ptBR: "Ouvindo espectro...", .en: "Listening to spectrum...", .es: "Escuchando espectro..."],
        "micro.card.physics_impulse": [.ptBR: "Impulso Físico!", .en: "Physics Impulse!", .es: "¡Impulso Físico!"],
        "micro.card.elastic_collision": [.ptBR: "Colisão Elástica 1.0", .en: "Elastic Collision 1.0", .es: "Colisión Elástica 1.0"],
        "micro.card.gate": [.ptBR: "PORTÃO", .en: "GATE", .es: "PUERTA"],
        "micro.card.seat": [.ptBR: "ASSENTO", .en: "SEAT", .es: "ASIENTO"],
        "micro.card.boarding": [.ptBR: "EMBARQUE", .en: "BOARDING", .es: "EMBARQUE"],
        "micro.card.on_time": [.ptBR: "NO HORÁRIO", .en: "ON TIME", .es: "A TIEMPO"],
        "micro.card.caustic_wave": [.ptBR: "Onda Cáustica Ativa", .en: "Caustic Wave Active", .es: "Onda Cáustica Activa"],
        "micro.card.tap_ripple_gpu": [.ptBR: "Toque para Ondular GPU", .en: "Tap to Ripple GPU", .es: "Toca para Ondular GPU"],
        "micro.card.adaptive_ds": [.ptBR: "Design System Adaptativo", .en: "Adaptive Design System", .es: "Sistema de Diseño Adaptativo"],
        "micro.card.liquid_swipe_desc": [.ptBR: "Transição fluida com curva bezier elástica inspirada em LiquidSwipe.", .en: "Fluid transition with elastic bezier curve inspired by LiquidSwipe.", .es: "Transición fluida con curva bezier elástica inspirada en LiquidSwipe."],
        "micro.card.back_details": [.ptBR: "VERSO • DETALHES", .en: "BACK • DETAILS", .es: "REVERSO • DETALLES"],
        "micro.card.front_gallery": [.ptBR: "FRENTE • GALERIA", .en: "FRONT • GALLERY", .es: "FRENTE • GALERÍA"],
        "micro.card.flip_desc": [.ptBR: "Perspectiva 3D com rotação em eixo Y e sombra dinâmica.", .en: "3D perspective with Y-axis rotation and dynamic shadow.", .es: "Perspectiva 3D con rotación en eje Y y sombra dinámica."],
        "micro.card.tab_home": [.ptBR: "Início", .en: "Home", .es: "Inicio"],
        "micro.card.tab_trending": [.ptBR: "Alta", .en: "Trending", .es: "Tendencias"],
        "micro.card.tab_alerts": [.ptBR: "Alertas", .en: "Alerts", .es: "Alertas"],
        "micro.card.tab_profile": [.ptBR: "Perfil", .en: "Profile", .es: "Perfil"],
        "micro.card.conf_ios": [.ptBR: "CONFERÊNCIA DE DESIGN", .en: "DESIGN CONFERENCE", .es: "CONFERENCIA DE DISEÑO"],
        "micro.card.vip_ticket": [.ptBR: "Ingresso VIP • Setor A", .en: "VIP Ticket • Sector A", .es: "Entrada VIP • Sector A"],
        "micro.card.date": [.ptBR: "DATA", .en: "DATE", .es: "FECHA"],
        "micro.card.date_val": [.ptBR: "14 OUT • 09:00", .en: "OCT 14 • 09:00", .es: "14 OCT • 09:00"],
        "micro.card.code": [.ptBR: "CÓDIGO", .en: "CODE", .es: "CÓDIGO"],
        "micro.card.hero_expanded": [.ptBR: "Hero Detalhe Expandido", .en: "Expanded Hero Detail", .es: "Hero Detalle Expandido"],
        "micro.card.tab_explore": [.ptBR: "Explorar", .en: "Explore", .es: "Explorar"],
        "micro.card.tab_collection": [.ptBR: "Coleção", .en: "Collection", .es: "Colección"],
        "about.menu.title": [
            .ptBR: "Sobre o VibeUI",
            .en: "About VibeUI",
            .es: "Acerca de VibeUI"
        ],
        "updates.menu": [
            .ptBR: "Verificar Atualizações...",
            .en: "Check for Updates...",
            .es: "Buscar Actualizaciones..."
        ],
        "updates.title": [
            .ptBR: "Atualizações do VibeUI",
            .en: "VibeUI Updates",
            .es: "Actualizaciones de VibeUI"
        ],
        "updates.idle": [
            .ptBR: "As atualizações ainda não foram verificadas.",
            .en: "Updates have not been checked yet.",
            .es: "Aún no se han buscado actualizaciones."
        ],
        "updates.check_now": [
            .ptBR: "Verificar Atualizações",
            .en: "Check for Updates",
            .es: "Buscar Actualizaciones"
        ],
        "updates.checking": [
            .ptBR: "Verificando atualizações...",
            .en: "Checking for updates...",
            .es: "Buscando actualizaciones..."
        ],
        "updates.up_to_date": [
            .ptBR: "Você está usando a versão %@. A versão mais recente é %@.",
            .en: "You are using version %@. The latest release is %@.",
            .es: "Estás usando la versión %@. La última versión es %@."
        ],
        "updates.available": [
            .ptBR: "Nova versão disponível: %@ → %@",
            .en: "A new version is available: %@ → %@",
            .es: "Hay una nueva versión disponible: %@ → %@"
        ],
        "updates.download": [
            .ptBR: "Baixar DMG",
            .en: "Download DMG",
            .es: "Descargar DMG"
        ],
        "updates.check_again": [
            .ptBR: "Verificar Novamente",
            .en: "Check Again",
            .es: "Volver a Buscar"
        ],
        "updates.failed": [
            .ptBR: "Não foi possível verificar atualizações: %@",
            .en: "Could not check for updates: %@",
            .es: "No se pudieron buscar actualizaciones: %@"
        ],
        "about.version": [
            .ptBR: "Versão %@",
            .en: "Version %@",
            .es: "Versión %@"
        ],
        "about.tagline": [
            .ptBR: "Nós \u{2764}\u{FE0F} as cores",
            .en: "We \u{2764}\u{FE0F} Colors",
            .es: "Nosotros \u{2764}\u{FE0F} los colores"
        ],
        "about.description": [
            .ptBR: "VibeUI é um estúdio nativo e de código aberto para a comunidade de desenvolvedores iOS, designers e profissionais de UI/UX. Crie e extraia paletas, meça cores, experimente fontes, animações, microinterações, transições e mapas, gere ícones para iOS e macOS e exporte código e cores para seus projetos.",
            .en: "VibeUI is an open-source native studio for the iOS developer, designer, and UI/UX community. Create and extract palettes, measure colors, explore fonts, animations, micro-interactions, transitions, and maps, generate iOS and macOS icons, and export code and colors for your projects.",
            .es: "VibeUI es un estudio nativo de código abierto para la comunidad de desarrolladores iOS, diseñadores y profesionales de UI/UX. Crea y extrae paletas, mide colores, explora fuentes, animaciones, microinteracciones, transiciones y mapas, genera iconos para iOS y macOS y exporta código y colores para tus proyectos."
        ],
        "common.copied": [
            .ptBR: "Copiado!",
            .en: "Copied!",
            .es: "¡Copiado!"
        ],
        "image.error": [
            .ptBR: "Não foi possível ler a imagem selecionada.",
            .en: "Could not read the selected image.",
            .es: "No se pudo leer la imagen seleccionada."
        ],
        "image.imported": [
            .ptBR: "Paleta extraída da imagem (%d cores)",
            .en: "Palette extracted from image (%d colors)",
            .es: "Paleta extraída de la imagen (%d colores)"
        ],
        "about.created_by": [
            .ptBR: "Criado por",
            .en: "Created by",
            .es: "Creado por"
        ],
        "palette.randomize": [
            .ptBR: "Gerar paleta aleatória",
            .en: "Generate random palette",
            .es: "Generar paleta aleatoria"
        ],
        "palette.phone_tokens": [
            .ptBR: "Tokens da paleta",
            .en: "Palette tokens",
            .es: "Tokens de la paleta"
        ],
        "palette.title": [
            .ptBR: "Paleta",
            .en: "Palette",
            .es: "Paleta"
        ],
        "palette.presets_title": [
            .ptBR: "Paletas prontas para começar",
            .en: "Ready-to-use palettes",
            .es: "Paletas listas para empezar"
        ],
        "palette.tokens_title": [
            .ptBR: "Tokens",
            .en: "Tokens",
            .es: "Tokens"
        ],
        "palette.live_preview_title": [
            .ptBR: "Liquid Glass — palco ao vivo",
            .en: "Liquid Glass — live stage",
            .es: "Liquid Glass — escenario en vivo"
        ],
        "palette.live_preview_description": [
            .ptBR: "Componentes atualizados com os tokens da paleta",
            .en: "Components updated with palette tokens",
            .es: "Componentes actualizados con los tokens de la paleta"
        ],
        "palette.new_badge": [
            .ptBR: "Novo",
            .en: "New",
            .es: "Nuevo"
        ],
        "palette.primary_action": [
            .ptBR: "Ação principal",
            .en: "Primary action",
            .es: "Acción principal"
        ],
        "palette.secondary_action": [
            .ptBR: "Secundária",
            .en: "Secondary",
            .es: "Secundaria"
        ],
        "palette.search_placeholder": [
            .ptBR: "Buscar token, animação ou preset…",
            .en: "Search tokens, animations, or presets…",
            .es: "Buscar tokens, animaciones o presets…"
        ],
        "save.choose_title": [
            .ptBR: "O que deseja salvar?",
            .en: "What would you like to save?",
            .es: "¿Qué deseas guardar?"
        ],
        "save.choose_message": [
            .ptBR: "Escolha o conteúdo. Ele será salvo em JSON para reabrir no VibeUI.",
            .en: "Choose the content to save as JSON for reopening in VibeUI.",
            .es: "Elige el contenido que se guardará en JSON para abrirlo en VibeUI."
        ],
        "save.content.palette": [
            .ptBR: "Paleta de cores", .en: "Color palette", .es: "Paleta de colores"
        ],
        "save.content.animation": [
            .ptBR: "Animação", .en: "Animation", .es: "Animación"
        ],
        "save.content.transition": [
            .ptBR: "Transição", .en: "Transition", .es: "Transición"
        ],
        "save.content.interaction": [
            .ptBR: "Microinteração", .en: "Micro-interaction", .es: "Microinteracción"
        ],
        "save.content.map": [
            .ptBR: "Mapa", .en: "Map", .es: "Mapa"
        ],
        "save.palette_title": [
            .ptBR: "Salvar paleta de cores", .en: "Save color palette", .es: "Guardar paleta de colores"
        ],
        "save.panel_title": [
            .ptBR: "Salvar: %@", .en: "Save: %@", .es: "Guardar: %@"
        ],
        "save.success": [
            .ptBR: "%@ salvo em JSON.", .en: "%@ saved as JSON.", .es: "%@ guardado en JSON."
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
        "save.unsupported_version": [
            .ptBR: "A versão deste arquivo não é compatível.",
            .en: "This file version is not supported.",
            .es: "La versión de este archivo no es compatible."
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
        "file.open": [
            .ptBR: "Abrir…",
            .en: "Open…",
            .es: "Abrir…"
        ],
        "fonts.drop_here": [
            .ptBR: "Arraste e solte uma fonte aqui",
            .en: "Drop a font file here",
            .es: "Suelta una fuente aquí"
        ],
        "fonts.drop_supported": [
            .ptBR: "TTF, OTF, TTC, OTC ou dfont",
            .en: "TTF, OTF, TTC, OTC, or dfont",
            .es: "TTF, OTF, TTC, OTC o dfont"
        ],
        "fonts.choose": [
            .ptBR: "Escolher fonte",
            .en: "Choose font",
            .es: "Elegir fuente"
        ],
        "fonts.text_size": [
            .ptBR: "Tamanho do texto",
            .en: "Text size",
            .es: "Tamaño del texto"
        ],
        "common.remove": [
            .ptBR: "Remover",
            .en: "Remove",
            .es: "Quitar"
        ],
        "common.export": [
            .ptBR: "Exportar",
            .en: "Export",
            .es: "Exportar"
        ],
        "export.choose_format.title": [
            .ptBR: "Exportar cores",
            .en: "Export colors",
            .es: "Exportar colores"
        ],
        "export.choose_format.message": [
            .ptBR: "Escolha um formato para salvar a paleta atual.",
            .en: "Choose a format to export the current palette.",
            .es: "Elige un formato para exportar la paleta actual."
        ],
        "export.format.swiftui": [
            .ptBR: "SwiftUI (.swift)",
            .en: "SwiftUI (.swift)",
            .es: "SwiftUI (.swift)"
        ],
        "export.format.motion": [
            .ptBR: "Metal e Motion (.swift)",
            .en: "Metal & Motion (.swift)",
            .es: "Metal y Motion (.swift)"
        ],
        "export.format.json": [
            .ptBR: "Tokens JSON OKLCH (.json)",
            .en: "JSON OKLCH tokens (.json)",
            .es: "Tokens JSON OKLCH (.json)"
        ],
        "export.format.css": [
            .ptBR: "Variáveis CSS (.css)",
            .en: "CSS variables (.css)",
            .es: "Variables CSS (.css)"
        ],
        "export.save_panel.title": [
            .ptBR: "Salvar exportação de cores",
            .en: "Save color export",
            .es: "Guardar exportación de colores"
        ],
        "export.saved": [
            .ptBR: "Exportação de cores salva.",
            .en: "Color export saved.",
            .es: "Exportación de colores guardada."
        ],
        "export.save_failed": [
            .ptBR: "Falha ao exportar: %@",
            .en: "Export failed: %@",
            .es: "Error al exportar: %@"
        ],
        "map.lat.placeholder": [
            .ptBR: "Latitude",
            .en: "Latitude",
            .es: "Latitud"
        ],
        "map.lon.placeholder": [
            .ptBR: "Longitude",
            .en: "Longitude",
            .es: "Longitud"
        ],
        "workspace.project_caption": [
            .ptBR: "Projeto de paleta · VibeUI",
            .en: "Palette project · VibeUI",
            .es: "Proyecto de paleta · VibeUI"
        ],
        "workspace.search": [
            .ptBR: "Buscar ou ir para…",
            .en: "Search or go to…",
            .es: "Buscar o ir a…"
        ],
        "workspace.active_palette": [
            .ptBR: "Paleta ativa · Light e Dark por token",
            .en: "Active palette · Light and Dark per token",
            .es: "Paleta activa · Light y Dark por token"
        ],
        "workspace.save_hint": [
            .ptBR: "Use Salvar e Salvar como… no menu Arquivo.",
            .en: "Use Save and Save As… from the File menu.",
            .es: "Usa Guardar y Guardar como… en el menú Archivo."
        ],
        "workspace.save_path": [
            .ptBR: "~/Library/Application Support/VibeUI/palette.json · formato v1",
            .en: "~/Library/Application Support/VibeUI/palette.json · v1 format",
            .es: "~/Library/Application Support/VibeUI/palette.json · formato v1"
        ],
        "phone.preview_title": [
            .ptBR: "Prévia no iPhone",
            .en: "iPhone preview",
            .es: "Vista previa en iPhone"
        ],
        "image.extract_title": [
            .ptBR: "Extrair de imagem",
            .en: "Extract from image",
            .es: "Extraer de imagen"
        ],
        "image.extract_description": [
            .ptBR: "Selecione uma imagem para extrair uma paleta. Os candidatos de cor e o contraste WCAG são avaliados antes de atualizar os tokens.",
            .en: "Select an image to extract a palette. Candidate colors and WCAG contrast are evaluated before tokens are updated.",
            .es: "Selecciona una imagen para extraer una paleta. Se evalúan los colores candidatos y el contraste WCAG antes de actualizar los tokens."
        ],
        "image.choose": [
            .ptBR: "Escolher uma imagem ou arraste a imagem aqui",
            .en: "Choose an image or drag it here",
            .es: "Elige una imagen o arrástrala aquí"
        ],
        "image.formats": [
            .ptBR: "PNG, JPEG, HEIC ou TIFF",
            .en: "PNG, JPEG, HEIC, or TIFF",
            .es: "PNG, JPEG, HEIC o TIFF"
        ],
        "palette.active": [
            .ptBR: "Paleta ativa",
            .en: "Active palette",
            .es: "Paleta activa"
        ],
        "fonts.title": [
            .ptBR: "Fontes",
            .en: "Fonts",
            .es: "Fuentes"
        ],
        "fonts.remove_notice": [
            .ptBR: "A fonte será registrada e aplicada à prévia no iPhone.",
            .en: "The font will be registered and applied to the iPhone preview.",
            .es: "La fuente se registrará y se aplicará a la vista previa del iPhone."
        ],
        "phone.transactions.search": [
            .ptBR: "Buscar transação, conta…",
            .en: "Search transactions, accounts…",
            .es: "Buscar transacciones, cuentas…"
        ],
        "phone.savings_goal": [
            .ptBR: "Meta de economia",
            .en: "Savings goal",
            .es: "Meta de ahorro"
        ],
        "phone.view_details": [
            .ptBR: "Ver detalhes",
            .en: "View details",
            .es: "Ver detalles"
        ],
        "phone.monthly_spending": [
            .ptBR: "Gastos do mês",
            .en: "Monthly spending",
            .es: "Gastos del mes"
        ],
        "phone.recent_activity": [
            .ptBR: "Atividade recente",
            .en: "Recent activity",
            .es: "Actividad reciente"
        ],
        "phone.view_all": [
            .ptBR: "Ver tudo",
            .en: "View all",
            .es: "Ver todo"
        ],
        "wcag.empty": [
            .ptBR: "Adicione tokens de texto e superfície para auditar o contraste.",
            .en: "Add text and surface tokens to audit contrast.",
            .es: "Añade tokens de texto y superficie para auditar el contraste."
        ],
        "about.support": [
            .ptBR: "Apoie o projeto no Ko-fi",
            .en: "Support the project on Ko-fi",
            .es: "Apoya el proyecto en Ko-fi"
        ],
        "help.menu": [
            .ptBR: "Ajuda do VibeUI",
            .en: "VibeUI Help",
            .es: "Ayuda de VibeUI"
        ],
        "help.title": [
            .ptBR: "Ajuda",
            .en: "Help",
            .es: "Ayuda"
        ],
        "help.subtitle": [
            .ptBR: "Guia dos recursos do VibeUI.",
            .en: "A guide to VibeUI features.",
            .es: "Guía de las funciones de VibeUI."
        ],
        "help.palette": [
            .ptBR: "Paletas e acessibilidade",
            .en: "Palettes and accessibility",
            .es: "Paletas y accesibilidad"
        ],
        "help.palette.detail": [
            .ptBR: "Escolha um preset ou gere uma paleta pela teoria das cores. Edite tokens nos modos claro e escuro, ajuste valores em OKLCH/CIELAB e confira a prévia no iPhone.",
            .en: "Choose a preset or generate a color-theory-based palette. Edit light and dark tokens, tune OKLCH/CIELAB values, and review the iPhone preview.",
            .es: "Elige un preset o genera una paleta basada en teoría del color. Edita tokens claros y oscuros, ajusta valores OKLCH/CIELAB y revisa la vista previa de iPhone."
        ],
        "help.image": [
            .ptBR: "Extrair cores de imagem",
            .en: "Extract colors from an image",
            .es: "Extraer colores de una imagen"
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
        "help.image.detail": [
            .ptBR: "Arraste uma imagem PNG, JPEG, HEIC ou TIFF para o painel, ou clique nele para escolher o arquivo. A imagem aparece inteira, com uma animação suave, e as cores dominantes surgem abaixo, numeradas como Cor 1, Cor 2 e assim por diante. A paleta do projeto também é atualizada.",
            .en: "Drag a PNG, JPEG, HEIC, or TIFF image onto the panel, or click it to choose a file. The full image is revealed with a smooth animation and the dominant colors appear below, numbered Color 1, Color 2, and so on. The project palette is updated as well.",
            .es: "Arrastra una imagen PNG, JPEG, HEIC o TIFF al panel, o haz clic en él para elegir el archivo. La imagen se muestra completa con una animación suave y los colores dominantes aparecen debajo, numerados como Color 1, Color 2 y así sucesivamente. La paleta del proyecto también se actualiza."
        ],
        "help.fonts": [
            .ptBR: "Fontes e tipografia",
            .en: "Fonts and typography",
            .es: "Fuentes y tipografía"
        ],
        "help.fonts.detail": [
            .ptBR: "Arraste arquivos TTF, OTF, TTC, OTC ou dfont para a área indicada. Edite o texto e o tamanho para ver a fonte na prévia do iPhone; o relógio permanece no estilo do sistema.",
            .en: "Drop TTF, OTF, TTC, OTC, or dfont files onto the target. Edit the sample text and size to see the font in the iPhone preview; the clock keeps its system style.",
            .es: "Arrastra archivos TTF, OTF, TTC, OTC o dfont al área indicada. Edita el texto y el tamaño para ver la fuente en el iPhone; el reloj conserva el estilo del sistema."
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
        "help.map": [
            .ptBR: "MapKit 3D",
            .en: "3D MapKit",
            .es: "MapKit 3D"
        ],
        "help.map.detail": [
            .ptBR: "Ajuste o estilo, a inclinação, a direção e a distância com os controles neumórficos, ou use sua localização com permissão. A prévia acompanha os valores, e o botão Copiar código copia o SwiftUI/MapKit gerado.",
            .en: "Adjust style, pitch, heading, and distance with the neumorphic controls, or use your location with permission. The preview follows these values, and the Copy code button copies the generated SwiftUI/MapKit.",
            .es: "Ajusta el estilo, la inclinación, la dirección y la distancia con los controles neumórficos, o usa tu ubicación con permiso. La vista previa refleja los valores y el botón Copiar código copia el SwiftUI/MapKit generado."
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
        "help.export": [
            .ptBR: "Exportar código e cores",
            .en: "Export code and colors",
            .es: "Exportar código y colores"
        ],
        "help.export.detail": [
            .ptBR: "Copie os trechos de código gerados. Salvar grava a paleta em JSON no local escolhido; Salvar como permite escolher paleta, animação, transição, microinteração ou mapa em JSON para reabrir.",
            .en: "Copy the generated code snippets. Save writes the palette as JSON to a chosen location; Save As saves a palette, animation, transition, micro-interaction, or map as JSON for reopening.",
            .es: "Copia los fragmentos de código generados. Guardar escribe la paleta en JSON en la ubicación elegida; Guardar como permite guardar una paleta, animación, transición, microinteracción o mapa en JSON para abrirlo de nuevo."
        ],
        "help.projects": [
            .ptBR: "Projetos e aparência",
            .en: "Projects and appearance",
            .es: "Proyectos y apariencia"
        ],
        "help.projects.detail": [
            .ptBR: "Use a barra lateral para alternar entre áreas, Light/Dark para testar a aparência e Abrir, Salvar e Salvar como no menu Arquivo. As alterações da paleta são salvas automaticamente. O idioma acompanha a preferência do sistema em português, inglês ou espanhol.",
            .en: "Use the sidebar to switch workspaces, Light/Dark to test appearance, and Open, Save, and Save As in the File menu. Palette changes autosave. The interface follows the system language in Portuguese, English, or Spanish.",
            .es: "Usa la barra lateral para cambiar de espacio, Light/Dark para probar la apariencia y Abrir, Guardar y Guardar como en Archivo. Los cambios de paleta se guardan automáticamente. La interfaz sigue el idioma del sistema en portugués, inglés o español."
        ],
        "help.updates": [
            .ptBR: "Atualizações",
            .en: "Updates",
            .es: "Actualizaciones"
        ],
        "help.updates.detail": [
            .ptBR: "No menu do app, escolha Verificar Atualizações para consultar as versões publicadas e abrir o download DMG quando houver uma versão mais recente.",
            .en: "Choose Check for Updates from the app menu to check published releases and open the DMG download when a newer version is available.",
            .es: "Elige Buscar Actualizaciones en el menú de la app para consultar las versiones publicadas y abrir la descarga DMG cuando haya una versión más reciente."
        ],
        "image.no_image.title": [
            .ptBR: "Nenhuma imagem carregada",
            .en: "No image loaded",
            .es: "No hay ninguna imagen cargada"
        ],
        "image.no_image.description": [
            .ptBR: "Escolha uma imagem para ver as cores extraídas aqui.",
            .en: "Choose an image to see extracted colors here.",
            .es: "Elige una imagen para ver aquí los colores extraídos."
        ],
        "image.extracted_palette": [
            .ptBR: "Cores extraídas",
            .en: "Extracted colors",
            .es: "Colores extraídos"
        ],
        "icon.platform.ios": [
            .ptBR: "iOS",
            .en: "iOS",
            .es: "iOS"
        ],
        "icon.platform.macos": [
            .ptBR: "macOS",
            .en: "macOS",
            .es: "macOS"
        ],
        "icon.export_set": [
            .ptBR: "Exportar conjunto de ícones",
            .en: "Export icon set",
            .es: "Exportar conjunto de iconos"
        ],
        "icon.export_platform": [
            .ptBR: "Exportar pacote de ícones para:",
            .en: "Export icon package for:",
            .es: "Exportar paquete de iconos para:"
        ],
        "common.cancel": [
            .ptBR: "Cancelar",
            .en: "Cancel",
            .es: "Cancelar"
        ],
        "icon.toast.zip_saved": [
            .ptBR: "icons.zip salvo.",
            .en: "icons.zip saved.",
            .es: "icons.zip guardado."
        ],
        "icon.error.archive": [
            .ptBR: "Não foi possível gerar icons.zip.",
            .en: "Could not create icons.zip.",
            .es: "No se pudo crear icons.zip."
        ],
        "workspace.section.studio": [
            .ptBR: "ESTÚDIO",
            .en: "STUDIO",
            .es: "ESTUDIO"
        ],
        "workspace.section.origins": [
            .ptBR: "ORIGENS",
            .en: "SOURCES",
            .es: "ORÍGENES"
        ],
        "workspace.section.stages": [
            .ptBR: "VISUALIZAÇÕES",
            .en: "STAGE VIEWS",
            .es: "VISTAS"
        ],
        "mode.image_extraction.subtitle": [
            .ptBR: "Extraia cores de imagens para criar uma paleta.",
            .en: "Extract colors from images to create a palette.",
            .es: "Extrae colores de imágenes para crear una paleta."
        ],
        "mode.fonts.subtitle": [
            .ptBR: "Visualize fontes personalizadas na prévia do iPhone.",
            .en: "Preview custom fonts on the iPhone mockup.",
            .es: "Previsualiza fuentes personalizadas en el iPhone."
        ],
        "color_meter.selected_color": [
            .ptBR: "Cor selecionada",
            .en: "Selected color",
            .es: "Color seleccionado"
        ],
        "color_meter.pick_title": [
            .ptBR: "Escolha ou capture uma cor",
            .en: "Choose or sample a color",
            .es: "Elige o captura un color"
        ],
        "color_meter.pick_description": [
            .ptBR: "Use o seletor ou capture uma cor diretamente da tela.",
            .en: "Use the picker or sample a color directly from your screen.",
            .es: "Usa el selector o captura un color directamente de la pantalla."
        ],
        "color_meter.choose_color": [
            .ptBR: "Escolher cor",
            .en: "Choose color",
            .es: "Elegir color"
        ],
        "color_meter.sample_screen": [
            .ptBR: "Capturar da tela",
            .en: "Sample screen",
            .es: "Capturar de la pantalla"
        ],
        "color_meter.convert_failed": [
            .ptBR: "Não foi possível converter a cor selecionada.",
            .en: "The selected color could not be converted.",
            .es: "No se pudo convertir el color seleccionado."
        ],
        "color_meter.values_title": [
            .ptBR: "Valores da cor",
            .en: "Color values",
            .es: "Valores del color"
        ],
        "color_meter.hex": [
            .ptBR: "HEX",
            .en: "HEX",
            .es: "HEX"
        ],
        "color_meter.rgb": [
            .ptBR: "RGB",
            .en: "RGB",
            .es: "RGB"
        ],
        "color_meter.cmyk": [
            .ptBR: "CMYK",
            .en: "CMYK",
            .es: "CMYK"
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
        "color_meter.palette_title": [
            .ptBR: "Paleta gerada",
            .en: "Generated palette",
            .es: "Paleta generada"
        ],
        "color_meter.palette_description": [
            .ptBR: "Uma paleta harmônica baseada na cor selecionada.",
            .en: "A harmonious palette based on the selected color.",
            .es: "Una paleta armónica basada en el color seleccionado."
        ],
        "color_meter.apply_palette": [
            .ptBR: "Aplicar ao projeto",
            .en: "Apply to project",
            .es: "Aplicar al proyecto"
        ],
        "color_meter.palette_applied": [
            .ptBR: "Paleta medida aplicada ao projeto",
            .en: "Measured color palette applied to the project",
            .es: "Paleta medida aplicada al proyecto"
        ],
        "color_meter.primary": [
            .ptBR: "Primária",
            .en: "Primary",
            .es: "Primaria"
        ],
        "color_meter.secondary": [
            .ptBR: "Secundária",
            .en: "Secondary",
            .es: "Secundaria"
        ],
        "color_meter.ocean": [
            .ptBR: "Oceano",
            .en: "Ocean",
            .es: "Océano"
        ],
        "color_meter.neutral": [
            .ptBR: "Neutro",
            .en: "Neutral",
            .es: "Neutro"
        ],
        "color_meter.highlight": [
            .ptBR: "Destaque",
            .en: "Highlight",
            .es: "Destacado"
        ],
        "fonts.sample": [
            .ptBR: "Uma interface clara começa com uma boa tipografia.",
            .en: "Great interfaces begin with thoughtful typography.",
            .es: "Una buena interfaz comienza con una tipografía cuidada."
        ],
        "fonts.loaded": [
            .ptBR: "Fonte carregada: %@",
            .en: "Font loaded: %@",
            .es: "Fuente cargada: %@"
        ],
        "transitions.reduce_motion": [
            .ptBR: "Reduzir movimento",
            .en: "Reduce motion",
            .es: "Reducir movimiento"
        ],
        "workspace.save.saved": [
            .ptBR: "Salvo",
            .en: "Saved",
            .es: "Guardado"
        ],
        "workspace.save.saving": [
            .ptBR: "Salvando…",
            .en: "Saving…",
            .es: "Guardando…"
        ],
        "workspace.save.saved_at": [
            .ptBR: "Salvo às %@",
            .en: "Saved at %@",
            .es: "Guardado a las %@"
        ],
        "workspace.save.failed": [
            .ptBR: "Falha ao salvar",
            .en: "Save failed",
            .es: "Error al guardar"
        ],
        "workspace.save.failed_toast": [
            .ptBR: "Falha ao salvar a paleta: %@",
            .en: "Could not save the palette: %@",
            .es: "No se pudo guardar la paleta: %@"
        ],
        "workspace.open.title": [
            .ptBR: "Abrir arquivo VibeUI",
            .en: "Open VibeUI file",
            .es: "Abrir archivo VibeUI"
        ],
        "workspace.open.failed": [
            .ptBR: "Não foi possível abrir o arquivo: %@",
            .en: "Could not open the file: %@",
            .es: "No se pudo abrir el archivo: %@"
        ],
        "fonts.release_failed": [
            .ptBR: "Não foi possível liberar a fonte %@.",
            .en: "Could not release font %@.",
            .es: "No se pudo liberar la fuente %@."
        ],
        "fonts.removed": [
            .ptBR: "Fonte personalizada removida.",
            .en: "Custom font removed.",
            .es: "Fuente personalizada eliminada."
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
        "fonts.apply_failed": [
            .ptBR: "Não foi possível carregar a fonte selecionada.",
            .en: "Could not load the selected font.",
            .es: "No se pudo cargar la fuente seleccionada."
        ],
        "fonts.applied": [
            .ptBR: "Fonte %@ aplicada à prévia.",
            .en: "Font %@ applied to the preview.",
            .es: "Fuente %@ aplicada a la vista previa."
        ],
        "image.read_failed": [
            .ptBR: "Não foi possível ler a imagem: %@",
            .en: "Could not read the image: %@",
            .es: "No se pudo leer la imagen: %@"
        ],
        "file.import_failed": [
            .ptBR: "Falha ao importar arquivo: %@",
            .en: "Could not import file: %@",
            .es: "No se pudo importar el archivo: %@"
        ],
        "color.variant": [
            .ptBR: "Cor da variante",
            .en: "Variant color",
            .es: "Color de la variante"
        ],
        "color.oklch.lightness": [
            .ptBR: "OKLCH · L — Luminosidade",
            .en: "OKLCH · L — Lightness",
            .es: "OKLCH · L — Luminosidad"
        ],
        "color.oklch.chroma": [
            .ptBR: "OKLCH · C — Croma",
            .en: "OKLCH · C — Chroma",
            .es: "OKLCH · C — Croma"
        ],
        "color.oklch.hue": [
            .ptBR: "OKLCH · H — Matiz",
            .en: "OKLCH · H — Hue",
            .es: "OKLCH · H — Matiz"
        ],
        "color.cielab": [
            .ptBR: "CIELAB · L a b",
            .en: "CIELAB · L a b",
            .es: "CIELAB · L a b"
        ],
        "variant.light": [
            .ptBR: "Claro",
            .en: "Light",
            .es: "Claro"
        ],
        "variant.dark": [
            .ptBR: "Escuro",
            .en: "Dark",
            .es: "Oscuro"
        ],
        "palette.synthesize_dark": [
            .ptBR: "Gerar tema escuro a partir do claro",
            .en: "Generate dark theme from light",
            .es: "Generar tema oscuro a partir del claro"
        ],
        "palette.synthesize_light": [
            .ptBR: "Gerar tema claro a partir do escuro",
            .en: "Generate light theme from dark",
            .es: "Generar tema claro a partir del oscuro"
        ],
        "image.extracted_count": [
            .ptBR: "%d cores",
            .en: "%d colors",
            .es: "%d colores"
        ],
        "image.color_number": [
            .ptBR: "Cor %d",
            .en: "Color %d",
            .es: "Color %d"
        ],
        "phone.toast.feature_card": [
            .ptBR: "Cartão em destaque · token Card",
            .en: "Featured card · Card token",
            .es: "Tarjeta destacada · token Card"
        ],
        "phone.toast.tab_color": [
            .ptBR: "Aba %@ · cor mapeada pela paleta atual",
            .en: "Tab %@ · color mapped from the current palette",
            .es: "Pestaña %@ · color asignado desde la paleta actual"
        ]
    ]

    static func string(_ key: String, language: AppLanguage) -> String {
        table[key]?[language] ?? table[key]?[.en] ?? key
    }

    static func format(_ key: String, language: AppLanguage, _ args: CVarArg...) -> String {
        let template = string(key, language: language)
        return String(format: template, locale: Locale(identifier: language.rawValue), arguments: args)
    }

    static func stageString(_ key: String, language: AppLanguage) -> String {
        string(key, language: language)
    }

    static func stageFormat(_ key: String, language: AppLanguage, _ args: CVarArg...) -> String {
        let template = stageString(key, language: language)
        return String(format: template, locale: Locale(identifier: language.rawValue), arguments: args)
    }
}

