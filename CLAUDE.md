# Minimalist Weather — iOS App

## Visão geral do projeto

App de meteorologia minimalista para iOS. Mostra apenas a previsão do dia atual com uma animação do tempo, temperatura e poucas informações. Envia uma notificação diária de manhã para o usuário abrir e ver o dia.

**Filosofia de design:** menos é mais. Uma tela, uma animação, uma informação principal. Nada de gráficos, nada de previsão semanal, nada de radar.

---

## Stack de tecnologia

| Camada | Tecnologia |
|---|---|
| Framework UI | SwiftUI |
| Dados meteorológicos | WeatherKit (Apple) |
| Localização | CoreLocation |
| Notificações | UserNotifications (local, sem servidor) |
| Animações | SwiftUI Animatable (nativo, sem dependências externas) |
| Widget home screen | WidgetKit (fase futura) |
| Persistência | UserDefaults (apenas preferências simples) |
| Background refresh | BackgroundTasks (BGAppRefreshTask) |

**Sem backend. Sem API keys expostas. Totalmente client-side.**

---

## Estrutura de pastas

```
MinimalistWeather/
├── App/
│   ├── MinimalistWeatherApp.swift       # @main, setup inicial
│   └── AppDelegate.swift                # background tasks, notificações
│
├── Features/
│   ├── Weather/
│   │   ├── WeatherView.swift            # tela principal
│   │   ├── WeatherViewModel.swift       # lógica, fetch, estado
│   │   └── WeatherCondition.swift       # enum de condições
│   │
│   ├── Animation/
│   │   ├── WeatherAnimationView.swift   # container que escolhe animação
│   │   ├── SunnyAnimationView.swift
│   │   ├── CloudyAnimationView.swift
│   │   ├── RainyAnimationView.swift
│   │   ├── StormyAnimationView.swift
│   │   ├── FoggyAnimationView.swift
│   │   └── NightAnimationView.swift
│   │
│   ├── Onboarding/
│   │   └── OnboardingView.swift         # permissões na 1ª abertura
│   │
│   └── Settings/
│       └── SettingsView.swift           # hora da notificação, °C/°F
│
├── Services/
│   ├── WeatherService.swift             # wrapper do WeatherKit
│   ├── LocationService.swift            # wrapper do CoreLocation
│   └── NotificationService.swift        # agendamento de notificações
│
├── Models/
│   └── DayWeather.swift                 # modelo de dados do dia
│
└── Utils/
    ├── TemperatureFormatter.swift       # °C / °F
    └── BackgroundColor.swift            # cor de fundo por condição
```

---

## Modelo de dados principal

```swift
// Models/DayWeather.swift
struct DayWeather {
    let condition: WeatherCondition
    let temperature: Double          // celsius
    let feelsLike: Double
    let high: Double
    let low: Double
    let precipitationChance: Double  // 0.0 a 1.0
    let cityName: String
    let isNight: Bool
    let fetchedAt: Date
}
```

---

## Enum de condições

```swift
// Features/Weather/WeatherCondition.swift
enum WeatherCondition {
    case clearDay           // sol limpo
    case partlyCloudy       // parcialmente nublado
    case cloudy             // nublado
    case lightRain          // chuva leve
    case heavyRain          // chuva forte
    case thunderstorm       // tempestade
    case foggy              // neblina / névoa
    case clearNight         // noite limpa
    case cloudyNight        // noite com nuvens

    // Inicializador a partir do WeatherKit
    init(from weatherCondition: WeatherKit.WeatherCondition, isDaylight: Bool) {
        // mapear condições do WeatherKit para o enum simplificado
    }

    var backgroundColors: (top: Color, bottom: Color) { ... }
    var animationName: String { ... }  // identificador da animação
}
```

---

## Tela principal — layout

```
┌─────────────────────────────┐
│                             │
│        [Cidade]             │  ← pequeno, topo
│                             │
│                             │
│      [ANIMAÇÃO grande]      │  ← ocupa ~40% da tela
│                             │
│          24°                │  ← temperatura, fonte grande
│          Chuva              │  ← condição em texto
│                             │
│    ↑28°  ↓19°    💧 70%    │  ← max/min e chuva, discreto
│         Sensação 22°        │  ← sensação térmica
│                             │
└─────────────────────────────┘
```

**Sem botões visíveis.** Configurações acessadas via long press ou swipe up.

---

## Animações — especificações

Cada condição tem sua própria `View` animada em SwiftUI puro. Todas as animações são **loops infinitos** e devem respeitar `@Environment(\.accessibilityReduceMotion)`.

### Lista de animações necessárias

| Condição | Arquivo | Elementos | Loop |
|---|---|---|---|
| Sol limpo | `SunnyAnimationView` | Círculo central + 8 raios girando suavemente | `.easeInOut`, 8s |
| Parcialmente nublado | `PartlyCloudyAnimationView` | Sol + nuvem se movendo na frente | translação X, 4s |
| Nublado | `CloudyAnimationView` | 2-3 nuvens se movendo em velocidades diferentes | translação X, 6-8s |
| Chuva leve | `LightRainAnimationView` | Nuvem + 5-7 gotas caindo em offset aleatório | queda Y, 1.2s |
| Chuva forte | `HeavyRainAnimationView` | Nuvem escura + 12+ gotas, mais rápidas | queda Y, 0.7s |
| Tempestade | `StormyAnimationView` | Nuvem + chuva + raio piscando ocasionalmente | raio: opacidade, 3s aleatório |
| Neblina | `FoggyAnimationView` | 3-4 faixas horizontais translúcidas se movendo | fade + translação X, 5s |
| Noite limpa | `NightClearAnimationView` | Lua + 6-8 estrelas com opacidade pulsando | `.easeInOut`, 2-3s offset |
| Noite nublada | `NightCloudyAnimationView` | Lua + nuvem cobrindo parcialmente | translação X, 5s |

### Estrutura base de uma animação

```swift
struct SunnyAnimationView: View {
    @State private var isAnimating = false
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    var body: some View {
        ZStack {
            // elementos da animação
        }
        .onAppear {
            guard !reduceMotion else { return }
            isAnimating = true
        }
    }
}
```

---

## Serviços

### WeatherService

```swift
// Services/WeatherService.swift
class WeatherService {
    func fetchTodayWeather(for location: CLLocation) async throws -> DayWeather
}
```

- Usa `WeatherKit.WeatherService.shared.weather(for:)`
- Busca `currentWeather` + `dailyForecast` (apenas o dia de hoje)
- Mapeia para `DayWeather`
- Armazena resultado em UserDefaults para uso offline e notificações

### LocationService

```swift
// Services/LocationService.swift
@MainActor
class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var location: CLLocation?
    @Published var cityName: String = ""
    @Published var authorizationStatus: CLAuthorizationStatus

    func requestPermission()
    func requestOneTimeLocation()  // não usa atualizações contínuas
}
```

- Pede localização apenas uma vez por abertura do app
- Usa `CLGeocoder` para resolver cidade a partir de coordenadas
- **Não monitora localização contínua** (respeita privacidade e bateria)

### NotificationService

```swift
// Services/NotificationService.swift
class NotificationService {
    func requestPermission() async -> Bool
    func scheduleDailyNotification(at hour: Int, minute: Int) async
    func cancelAllNotifications()
}
```

- Usa `UNCalendarNotificationTrigger` — notificação local, sem servidor
- Agendada para todo dia às 7h por padrão (configurável)
- Conteúdo da notificação: "Bom dia! Confira como vai ser o dia hoje."
- Se `BGAppRefreshTask` disponível, atualiza o texto com temperatura real

---

## ViewModel principal

```swift
// Features/Weather/WeatherViewModel.swift
@MainActor
class WeatherViewModel: ObservableObject {
    @Published var weather: DayWeather?
    @Published var isLoading: Bool = false
    @Published var error: WeatherError?

    private let weatherService: WeatherService
    private let locationService: LocationService

    func loadWeather() async
    func refresh() async
}

enum WeatherError: LocalizedError {
    case locationDenied
    case weatherUnavailable
    case networkError
}
```

---

## Onboarding (primeira abertura)

Fluxo de 2 passos simples:

1. **Localização** — tela com ícone + texto explicativo + botão "Permitir"
2. **Notificações** — tela com ícone + texto explicativo + botão "Ativar" (pode pular)

Depois do onboarding, nunca mais aparece. Controlado por `UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")`.

---

## Configurações

Acessadas via **long press na tela principal** ou swipe up.

| Configuração | Tipo | Padrão |
|---|---|---|
| Unidade de temperatura | °C / °F | °C |
| Horário da notificação | Hora (0-23) | 7h |
| Notificações ativas | Bool | true |

---

## Cores de fundo por condição

O background é um gradiente vertical que muda conforme a condição. Use `LinearGradient` com animação de transição suave (`.animation(.easeInOut(duration: 1.0))`).

| Condição | Cor topo | Cor base |
|---|---|---|
| Sol | `#87CEEB` | `#FFF4B8` |
| Parcialmente nublado | `#7BA7BC` | `#B8C8D4` |
| Nublado | `#8090A0` | `#A8B4BC` |
| Chuva leve | `#4A6B8A` | `#6B8A9C` |
| Chuva forte / tempestade | `#2C3E50` | `#4A5568` |
| Neblina | `#C8C0B4` | `#D8D0C8` |
| Noite limpa | `#0A1628` | `#1A2A4A` |
| Noite nublada | `#1A2030` | `#2A3040` |

---

## Tipografia

Usar **SF Pro** (fonte do sistema iOS — não requer importação).

| Elemento | Estilo SwiftUI |
|---|---|
| Temperatura principal | `.system(size: 88, weight: .thin)` |
| Condição em texto | `.system(size: 22, weight: .light)` |
| Cidade | `.system(size: 16, weight: .regular)` |
| Dados secundários | `.system(size: 14, weight: .regular)` |

Todas as fontes em `.foregroundStyle(.white)` com `.shadow(radius: 4)` leve para legibilidade sobre o background colorido.

---

## Permissões necessárias (Info.plist)

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Para mostrar o tempo da sua cidade</string>

<key>NSUserNotificationUsageDescription</key>
<string>Para te lembrar de ver o tempo toda manhã</string>
```

Adicionar capability **WeatherKit** em Xcode > Signing & Capabilities.

---

## Fases de implementação

### Fase 1 — Foundation
- [ ] Criar projeto Xcode (iOS 17+, SwiftUI)
- [ ] Adicionar capability WeatherKit
- [ ] Implementar `LocationService` com permissão e geocoding
- [ ] Implementar `WeatherService` com fetch básico
- [ ] Criar `DayWeather` model e `WeatherCondition` enum
- [ ] `WeatherViewModel` conectando os dois serviços

### Fase 2 — Tela principal
- [ ] Layout base da `WeatherView`
- [ ] Background com `LinearGradient` dinâmico por condição
- [ ] Exibir temperatura, condição, cidade
- [ ] Exibir dados secundários (max/min, sensação, chuva)
- [ ] Estado de loading (skeleton ou fade)
- [ ] Estado de erro com mensagem amigável

### Fase 3 — Animações
- [ ] `WeatherAnimationView` container com switch por condição
- [ ] `SunnyAnimationView`
- [ ] `CloudyAnimationView` e `PartlyCloudyAnimationView`
- [ ] `RainyAnimationView` (leve e forte)
- [ ] `StormyAnimationView` com raio
- [ ] `FoggyAnimationView`
- [ ] `NightClearAnimationView` e `NightCloudyAnimationView`
- [ ] Respeitar `accessibilityReduceMotion`

### Fase 4 — Notificações
- [ ] `NotificationService` com agendamento local
- [ ] Agendar notificação diária às 7h no onboarding
- [ ] `BGAppRefreshTask` para atualizar conteúdo da notificação com temperatura real

### Fase 5 — Onboarding e Settings
- [ ] `OnboardingView` com fluxo de 2 passos
- [ ] `SettingsView` acessível via long press
- [ ] Persistir preferências em UserDefaults

### Fase 6 — Polish
- [ ] Transições suaves ao trocar condição
- [ ] Animação de entrada dos dados (fade + slide)
- [ ] Haptic feedback leve ao abrir via notificação
- [ ] Testar em diferentes tamanhos de tela (SE, 15 Pro Max)
- [ ] Modo escuro verificação (backgrounds noturnos já são escuros)

---

## Requisitos mínimos

- iOS 17.0+
- Xcode 15+
- Dispositivo ou simulador com localização configurada
- Conta Apple Developer (necessária para WeatherKit — funciona com conta gratuita em simulador, requer paid account para device)

---

## Notas para o Claude Code

- Sempre usar `async/await` — sem callbacks ou Combine
- `WeatherViewModel` deve ser `@MainActor`
- Animações SwiftUI devem usar `withAnimation` ou `.animation()` modifier — sem `UIKit`
- Não usar bibliotecas de terceiros (sem SPM packages) a menos que explicitamente solicitado
- Todo texto visível ao usuário em português brasileiro
- Priorizar legibilidade de código sobre otimização prematura
- Cada `View` deve ter no máximo ~100 linhas — extrair subviews quando necessário
