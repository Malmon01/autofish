# autofish

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Malmon01/autofish/main/main.lua?t="..os.time()))()
```

- On/off: tap the green "ออโต้: เปิด" button on screen (red = off), or `getgenv().AF.On=false`
- Min price: tap the yellow "ขั้นต่ำ" box on screen and type a number, or `getgenv().AF.Min=500`
- Big fish: under min → release; free tie slot → tie; boat full → swap out the cheapest tied fish if the new one is worth more, else release
- When the bucket is full: opens it and throws out (ทิ้ง) every fish under min; pauses only if all fish are keepers
- Flip minigame direction: `getgenv().AF.Right=false`
- Cast hold seconds: `getgenv().AF.Charge=1`
- Minigame look-ahead seconds: `getgenv().AF.Lead=.1` (0 = no prediction)
- Cast tap point (screen fraction): `getgenv().AF.X=.6` `getgenv().AF.Y=.3`
