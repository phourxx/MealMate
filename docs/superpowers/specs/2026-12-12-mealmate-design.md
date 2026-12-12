# MealMate — Design

Date: 2026-12-12
Status: Approved 2026-12-12

## Intent

MealMate is a personal project: a simple, pleasant phone app for discovering
meals, reading recipes, and saving favourites. The goal is an app that feels
good to use, built on tidy code. It is not a portfolio or assignment piece,
so we skip extra polish that only reviewers would see.

## Goals

1. **Discover and search recipes**: search by name, browse by category, get a
   random meal.
2. **View ingredients and instructions**: a full recipe page.
3. **Save favourite meals**: persisted on the device across app restarts.
4. **Handle loading and network errors**: every screen that loads data shows
   a loading state, a friendly error with Retry, and an empty state where it
   applies.

## Non-goals

- User accounts, sign-in, cloud sync.
- A backend of our own.
- Multi-ingredient search and the "latest meals" list (TheMealDB paid tier).
- Meal planning, shopping lists, nutrition.
- Full offline recipes. Only the Favourites *list* works offline, see below.

## Anti-goals

- Blank screens or raw exception text when the network fails.
- Favourites that disappear on restart, or that go out of sync between screens.
- Heavy architecture or boilerplate out of proportion to a three-screen app.

## Constraints

- **Platform:** Flutter (Dart), targeting Android and iOS. Web is not a target
  but should not be deliberately broken.
- **Data source:** TheMealDB free API, test key `1`.
  Base URL `https://www.themealdb.com/api/json/v1/1/`.
- **State management:** Riverpod (user's decision).
- **Storage:** shared_preferences (user's decision).

## Approaches considered

| Approach | Trade-off | Outcome |
|---|---|---|
| **Riverpod** | Built-in loading/data/error state on every async call (`AsyncValue`). Favourites stay in sync everywhere. A few new concepts to learn. | **Chosen.** Requirement 4 comes almost for free, and it scales cleanly. |
| Provider + plain state | Fewest concepts, but loading/error/retry would be hand-written per screen. | Rejected: repetitive and messy as screens grow. |
| Bloc | Very structured, but heavy boilerplate. | Rejected: overkill for three screens. |

Storage: shared_preferences, chosen by the user. A JSON list is enough for a
favourites list. Hive or Isar would add weight we don't need.

## TheMealDB endpoints used

| Purpose | Endpoint | Notes |
|---|---|---|
| Search by name | `search.php?s={query}` | Full meal objects. |
| Category list | `categories.php` | Name, thumbnail, description. |
| Meals in category | `filter.php?c={category}` | **Partial** objects: only `idMeal`, `strMeal`, `strMealThumb`. |
| Meal detail | `lookup.php?i={id}` | Full meal object. |
| Random meal | `random.php` | Full meal object. |

API quirks the builder must handle:
- No results returns `{"meals": null}`, not an empty list. Treat this as empty,
  not as an error.
- Ingredients and measures are flat fields `strIngredient1..20` and
  `strMeasure1..20`. Blank, whitespace-only, or null entries must be skipped.
- `strYoutube`, `strSource`, `strTags`, `strArea`, and `strCategory` may be
  null or empty.
- Instructions are one string with `\r\n` line breaks, sometimes prefixed
  with "STEP 1" or numbers. Split on line breaks and drop empty lines. Stripping
  existing numbering prefixes is left to the builder.

## Screens

Bottom navigation with two tabs: **Home** and **Favourites**. The detail screen
is pushed on top of either tab.

### Home (discover & search)

```
 MealMate                      🎲   ← "Surprise me": random meal → detail
 🔍 Search meals...
 (Beef)(Chicken)(Dessert)(Vegan)…   ← horizontal category chips
 ┌──────┐ ┌──────┐
 │ img ♡│ │ img ♡│                  ← 2-column grid, tap → detail
 │ name │ │ name │
 └──────┘ └──────┘
```

- Category chips come from `categories.php`. On launch, the first category is
  selected and its meals are shown.
- Typing in the search bar searches by name (debounced, ~400 ms). While the
  query is non-empty the grid shows search results and no chip is
  highlighted. Clearing the query returns to the selected category.
- "Surprise me" fetches `random.php` and opens the detail screen.
- Meal cards show photo, name, and a heart toggle.
- States: skeleton/placeholder cards while loading. A full-area error with a
  Retry button on failure. "No meals found for '…'" for empty searches.
- Pull-to-refresh on the grid.

### Meal detail

- Large hero photo, meal name, category and cuisine (area) tags, and a heart
  toggle in the app bar.
- Ingredients: list of "measure + ingredient" rows.
- Instructions: numbered steps.
- "Watch on YouTube" button only when `strYoutube` is present. It opens
  externally.
- States: loading indicator; error with Retry; the screen is always reached
  with an id and loads full detail via `lookup.php`, because category results
  are partial.

### Favourites

- Same card grid as Home, listing saved meals, most recently added first.
- Works offline: it renders only from stored data (id, name, photo URL,
  category, area), and photos come from the image cache.
- Tapping a card opens the detail screen, which needs the network. Offline,
  it shows the standard error with Retry.
- Un-hearting removes the meal immediately.
- Empty state: a short message pointing back to Home.

## Data and state

- **Models:** `MealSummary` (id, name, thumbUrl, category?, area?) and
  `MealDetail` (summary fields plus ingredients list, instructions steps,
  youtubeUrl?, tags). `Category` (name, thumbUrl).
- **API client:** one class wrapping `http` calls, with a timeout of about
  10 s. It turns failures into a small set of app errors (no connection,
  timeout, server/parse error) so the UI can show friendly text.
- **Favourites:** a Riverpod notifier holding the list of `MealSummary`,
  loaded from shared_preferences at startup and written back as one JSON
  string under a single key on every change. Every heart in the app reads
  from and writes to this notifier, so all screens stay in sync.
- When a meal is favourited from a category grid (partial data), store what is
  known. Category and area may be missing, which is acceptable.

## Packages (builder may adjust versions)

- `flutter_riverpod`, for state
- `http`, for API calls
- `shared_preferences`, for favourites
- `cached_network_image`, for photo caching
- `url_launcher`, for YouTube links

## Calls I made (user can override)

- Riverpod without code generation, to keep the toolchain simple.
- Plain `Navigator` and `NavigationBar`, no routing package.
- Material 3 with a green seed colour (`0xFF2E7D4F`), following system light/dark mode.
- "Surprise me" random meal and the YouTube link are additions the user saw
  and did not object to.
- "Surprise me" fetches `random.php` first, showing a spinner on the button
  and the standard error on failure, then opens the detail screen with the
  returned id. The detail screen re-fetches by id, which costs one cheap extra
  call and keeps the screen single-purpose.
- Favourite photos use a long-lived image cache (a dedicated cache manager
  with a long stale period and a generous object limit). If an image is
  missing offline, the card shows a placeholder instead of breaking.
- Tests: unit tests for JSON parsing (including the quirks above) and the
  favourites store, plus widget tests for loading, error, and empty states.
  No integration tests.

## Left to the builder

- Folder layout, naming, and file structure.
- Exact visual styling, spacing, and skeleton design.
- Stripping step numbering from instructions.
- Exact error message wording, as long as it is friendly and offers Retry.
