# autofish

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Malmon01/autofish/main/main.lua?t="..os.time()))()
```

- Stop: `getgenv().AF.On=false`
- Min price: tap the yellow "ขั้นต่ำ" box on screen and type a number, or `getgenv().AF.Min=300`
- Big fish: under min → release; free tie slot → tie; boat full → swap out the cheapest tied fish if the new one is worth more, else release
- Pauses when crate and bucket are both full, resumes after selling
- Flip minigame direction: `getgenv().AF.Right=false`
- Cast hold seconds: `getgenv().AF.Charge=1`
- Minigame look-ahead seconds: `getgenv().AF.Lead=.15` (0 = no prediction)
- Cast tap point (screen fraction): `getgenv().AF.X=.6` `getgenv().AF.Y=.3`
