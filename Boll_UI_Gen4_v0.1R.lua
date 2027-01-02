--[[
    Boll UI Gen 4 v0.1R
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Boll = {Version = "0.1R"}
local rgb = Color3.fromRGB
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local WIDTH, HEIGHT = 600, 420

---------------------------------------------------------------- темы
local THEMES = {
    Midnight = {bg = rgb(18,17,36), panel = rgb(27,25,52), item = rgb(40,37,74), line = rgb(92,76,164),
        accent = rgb(128,70,232), icon = rgb(214,178,255), text = rgb(242,240,255), muted = rgb(166,160,204)},
    Crimson = {bg = rgb(30,11,19), panel = rgb(44,17,28), item = rgb(63,25,40), line = rgb(146,48,76),
        accent = rgb(214,38,82), icon = rgb(255,170,192), text = rgb(255,238,242), muted = rgb(204,152,166)},
    Terra = {bg = rgb(13,19,46), panel = rgb(21,30,66), item = rgb(33,45,92), line = rgb(214,174,82),
        accent = rgb(104,76,212), icon = rgb(255,218,128), text = rgb(255,255,255), muted = rgb(178,188,228), pixel = true},
}

---------------------------------------------------------------- пиксель-арт
-- значки и логотип: маленькие PNG с урезанной палитрой
local LOGO_PNG = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAYFBMVEUAAADv4vWWS9WBLNNKE59yG9C5ht1bFrQ6EYlKE59KE59bFrRbFrRyG9A6EYkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASEu2lAAAAIHRSTlMA//////////+UR0eUR5QAAAAAAAAAAAAAAAAAAAAAAJXsPfgAAAHfSURBVHja7ZrRbsJADASBFkhL2///3HqljLSKgipBint05wmSy3mQLN/5wm4XQggh3MFH8VZ8FhH4fwIKvi9einPxcIkItAoQHIGHS0SgVcCDu4B4LX5dIgKtAl+FBz8Vh8IltDhF4DkF3gsVGwVdCohjoSScigg8p4ASUIEQ8OBCckpCCWhsBMYXUNIpqTQxDYgHPBrnGV1HQM/omua4FBEYU+A0w8RKMgUkGf2+AuneNEOy6pkIjC1A0dGkLDj7FZDQOH3mOSViBMYV8IkoOC5AUeI7wT05IzC2gIqINx/LJCSQC2icj795cxKBdgHBhArihxDXCpECMg5Z/ZAIjCugBGKzuSbghYhixRg9d3ejGoF2ASUQGxEkXED3/DsbUxJQzUkExhYQakpJRDae1xYjko/DLArYTRuSCPwZAb2A8ET8aTHisApBfb5rQYpAq4AS0BsMisxhBQ++vB6BcQU4bHIJFiR/UUXxoTmliWVRurkQRaBdwBcimg1fbDzROKAk6Cabkgi0CyDhGw0m5zCKpCMJPfgmL7Ij0C4gVEgmgyaUDcfyZYXY9I8MEWgXQEIbVIrT8jCCpLvMbP72PALtAmvFiYKzadGJwBAC3rSKlj+3R6BdIIQQQghPwzcNT3HB5PbQ1QAAAABJRU5ErkJggg=="
local ICONS = {
    filter = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABUElEQVR42u2bvQ3CMBCFE8ROcZEmY2QZFyzDBrQUpDATpKRmCxqMxAkrxLGTc/S9hj+F+NO9pzsbUVUIIYTQdqpjL2xd3oUNJu66w94qBJB2HWOzcmvyLMj6Jy4uW1gOIC0Z8tkJZcVmXpi8r8xWKEtYDqCtMySzM4rPz+/H6z3zysT9e/F+KEtYDiAtfchK74rXpybvwkYqBFDhZwq+H3XN7yytLdn/mOUA0t6HPh513zNUrzQ7WA4gbRmaypLJvDA3MztYDiBts9zUjOfPHC5KsoPlANLah6bOHAwVAogMzVKu2W5p/8FyAJXWh1JlKVV2sBxApeyHUu2TUmcHywEEEEAAAQQQQOyH0ulJhQACCCCAAAIIIICKneVCelAhgMjQouzI/x0NhgoBRIb+6TepfwfCcgDtNUN2pX6D5QBSojr1F7Zu3cxgOYAQQkXrBeV+TTBQzly3AAAAAElFTkSuQmCC",
    shield = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABlUlEQVR42u2csQ3CMBBFDWIRSiYgBQ1jsEwKFqFkg7QUUMAEKVmFAjsShxzb2CF28n5jpATC193Tv1gBpRBCMVr860K7+3u9VcNeZzm1CmEod61SM2LTfqtfOM6LZYyWw1BuOeRiw+i67T/e6nVjOV7r9fKIY4yWw1AuDBl2XGxIRmLly5iNJVoOQ7nOcu2fvlBLhTCEIQxhCEMYwhCGks9yQ+ms1wMVwtDEGXomvvBd7BEovXdRUSEMkUNB7HT7a/rAUbPUUCEMzZQhw0jlyY7cQ2+oEIZmylDobJaaHVoOQ7kyVKt+FlyzmWFJPn+Qmh1aDkO5MeR7n9KxJZ6Hk++Xs1v0/RMth6HCZjlXHrlYGmp2o+UwNLK8f/sQyoDMj1B2QvOHlsNQKXsKJo/WjvPMcTMDnqgQhmaeQ7Y8Ss3G88f8oeUwVEoOheYRFcIQDH3KtnetIpmKzR9aDkOl5dAXS+qTqbUnMyoRO7Qchkpj6Isl5ZdPMm+sn0OFMDQThkLzKVXe0HIYykT8NxYthyGE0Jh6AXb1bWAP3bzMAAAAAElFTkSuQmCC",
    home = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABVUlEQVR42u2bsQ3CMBBFE8QyTECKNIzBMikYipYCijBBZsgWFPgaIwub5OxzeL+JBBLJk/9TzgGahhCyJG2uE/Xj+/jodM+z29oKAWQ9+1zunI7uBWWXqBxAW3FI3Lk7dyZ5Q9klKgdQ7Q4F3XE5K7tE5QCq1aFv7jSZXKJyANXmUKo72i5ROYCsOyTOSH51J9YlSaxTVA6gzGlT3RFnJJPShR3ccXDH2zPOJSoHkDWHfHeuhS50jHSJygFkZZaz4o6ki9w3UTmASjtkzZ1Ul6gcQKVmuY/fE4S6W3iWC0VmPCoHUOn9UB8oa6n7kr8PCoX7EEBWZjl/f9GPti6Y53IA1fJMQXv26lghgHBo0ex1UZoNqRxA1h2aF85e/mw4s0IAAQQQQAABBBBAAAEEEEAAAVRjop8pDCufeGCFANpGkv/7EJtv34Wu/XlUDiBCCCHkD/MC0p9P3JHdWSwAAAAASUVORK5CYII=",
    player = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABQ0lEQVR42u3cz42CQBiGcTQ2slXgwQrswGZoZbvwugc9YAW24wmSnSx/h0HG/b0nEhB5Mt8TvhkIRSEiMdmlOvGp7t9/P6b53/2njRCgreeQyp1b+ff+qtmo07ik5ADl6lDozrPjuEuzUaZxSckBys2hse6s5ZKSA5SLQ3PdSe2SkgMECBAgQIAA6eXGpwp7MiMEiEOj0s5X6t/zmanTmObnPw9rCoD+531orktLu6PkAOXq0JBLXVnaHSUHKHeHuhwxQoA41J/wvbhbOW0toqg77mdGCFAe2cW6EzpznXiec+BUbI+n5ABt3aHQnevCFxS71qDkAG21l0vtTpNWmZnv/ig5QFtzKHTne6UL+5rpkpIDBAgQIECAAOnl3tfDxfZ0Sg4QIECAPmtNoTJCgAD1ZfD50ND3edaOdTlAIiIi0uYFlz5Jf7IfRkoAAAAASUVORK5CYII=",
    teleport = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABh0lEQVR42u2ZsQ3CMBBFDWIRSiYIBQ0tG7AMBYtQsgEtBRRhgpRZhSZG4pCVM3ZCzryrQpRAvvyf/ndwjmGYlJnl/sJNHXf9fZ339+elrRCCpj6L3OzcKt31B39Q52UJyyHICkMybzw7jfL+vT+o3llKzScsh6Cpd7lQ3jSJD7IS+XR9fMcSlkOQtS7XZHqQhhVCUOEMyfzRev4c6nCRHU+bR1gOQVNjKJUd38mcYGMolrAcgqx1uT52Pjxfx7GE5RBUGkNt4HytfBfwOt/dcOxYurBCCEIQghBEDiXMWrl/kfurCyuEoD9h6CBZiWTJz1DsYDkE/WjU/7H6/NhWOpb87MRnLTva/RWWQ5AVhsbqYt+yg+UQZG0/pO12rBCCyKFx8ig1f7AcgqzlkMyjJSuEIBiKGvlfqX8PF8tSmyl/sByCrHW5vm53GpkdLIcgq11uat0OyyHIag5p82io/MFyCColh36dR1gOQdYZCr1rcAPnD5ZDUCldLtTtPhhjhRDEMAzj3BMQK2L1zaHC7gAAAABJRU5ErkJggg==",
    world = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABvklEQVR42u2bsXHDMAxFlVwWyRRSkcZjZBkWXiRlNlDrQimUCVx6lRQxdSfYOIKUFIPK+42PIk37H/EMkD42DUIIIfQ4Pa094ds4b391ef1L9by3FcKQd72szczQ/r6G+ED0H1oxwcpMEXIYqiUPRXYGwURk5/Q9Zya2JUtH5X2lLBFyGPKehyQ75+vzT8HATT5q7jMVru33OKCd56dclgg5DHllKJedszLPlHcES8eVWCLkMOSNIY2drVXKEiGHIS8M/TU7QbJTyBIhhyGvtdxFtEelhuuN83WCDVnT9awQhiplSOaf3skX7Yz5iJDDkJc8FAprsaXjAiuEocoZmn7XR9sE1vGpccWfS8hhyHktl8wXifGpcdZ5tPHUchjyfqaQux/qVxrHmQKG9rIf6lghDGFo0X7Ieta8NXPyLJ39EIZqqeUiG6/i+dRW/t/5yGRiML6PkMNQLQzdnJO191naWhdj/iHkMOQ1D+WypOWtrdkh5DDklSEzS/KeUOKsW6vhStkh5DD0IC2+g3dQWEndwdPuF3EHD0P/hSHJUpRkSru/qvVzFxxDe63lkjVeI2q90n5WCEMIIYQQsuoH3KmWiER9gC8AAAAASUVORK5CYII=",
    heart = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABSUlEQVR42u2Zuw3CMBRFE8QilEyQFCzCMqxCyQa0FKEwE1BmFRqMhMFxnuPEz9G5DSAllo58j/yhqgghhBBCSKmppS8czLjn7u0y47jZrG2GANKerdSdrhl+7mS/mP8OpBqHygFUikNu55+B54/2S/PtgM3UcUIuUTmAtOzlpO74snd+x45zeX/eHsMuUTmAcjuUyp25EnKJygEEEEAAres81DNDAAEEEEAAZViH7N1yywwBBJDIoc8Z3d5JNzpcMoG7BCoHkLZ1SItLY92hcgBpvVPI5ZLUHSoHkFaHlnYp1h0qB1Cm1LEvuv/FXjO7Q+UA0r4O+WLv73bMEEA4JIpvbyd1qU+0/lA5gEpdh2JdSu0OlQOotPPQ2HPSeSF3qBxApa5D2s5JVA6g0h3y7e2qmdcfKgfQWvZyvr3dj2PMEECEEEIImZoXvvlY28BQ47YAAAAASUVORK5CYII=",
    bolt = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABRUlEQVR42u2aMQ7CMBAEA8qfkoKGlkf5K5T8gJaCFOYFlHyFhhRYhFzs2D47sw0UJ2DkXa0PpWkQQiHapf7Cg5XNDb3f5+9rOyGAtKtNnZ1793/OjG+sX5awHEC19ZCbnefE3OXzenvQQwABBBBA9FB5/YPlAKplH5JmhxMCiB4Ky87a/YPlAAIIIIC22UNu/1xn5q3TP1JJewrLAVRKhpZmx9VJOGcW3vmwHEDaMxSaHams576E5QBKrFbbD/LNDpYDSHsPxe6f0OxgOYC09tCYnWP3vZ/MqeeEAKKHfmZJKt//6XhOAaBa9yGpt6VZWzs7WA4g7T20dF86T8y9ImUHywGkvYdCFTs7WA6gWjOUKjtYDiCAAAJom/vQ1B6Uun+wHEC13OVyZQfLAVR6hkzm7GA5gEq9y7l3ulzZwXIAIYSK1Bv2L1/RurbdaQAAAABJRU5ErkJggg==",
    fire = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABg0lEQVR42u2aPRKCMBCF0fEinEIKGltv4GUouIi3oLXQQk9g6VUsZCmYiUlIlknC9xr8XebNvjcvWVJVAIAQ7Na6Ufv8XR+N7n32pXUIQqnjsJZ3TsfxA2UvITkIleYhQT9eO2UvITkIleIhyZ/76Jk3HYIQHoqCi7xQyiMkB6HSPeTrJd9ZBJKDUO4e8l3Dmbwk8J1FIDkIbSWHbBAPdkgOQoV5qLWsuUT7g2ddKdcv/D+Sg1DqHlrrOc9AhyBUeA6ZnvPQIQhtlJD1rI9tjXaOnCMmiFVvr//5h+QglNtMYfD0QEOHIISHgvJDZtgNHYJQ4R4KnbMZ117jF6HzNyQHoVxyqFNag2nVRXIQSn2mcLX8/uO493et61oPyUEo9f2Q5EatlEc1HYJQoTnkmhu+eWGru7QekoNQqjlky43pveM5Bt81IpKDUO45FGsfo5VnSA5CueSQ6z7GlEuxcwfJQSi3HJrn0XQGNRKW5g+Sg1BuHpp7KRZCz4EjOQgBALLCF02rb8u4dt5GAAAAAElFTkSuQmCC",
    car = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABU0lEQVR42u2bPRKCMBCFg+NFOEUobGy9gaUXsfAi3IKWQgs8hbW3sErhOjsBNpCo31fhOOzkDe9NflicAwAAAAAAAACYTmUtsBvSDujW2O7f/NoTQlDpbK3Zufo0AzmHi8GWJSyHoG/JkJqBmRzDhbdlCcshqPQMyfknZKe/2wZy8TwhBP33PDR3PyP3U41xPsJyCMqdodgZQZh/upXOGGJ1ZbawHIJWppp6RqBl52AcyNS6cg0ZsoTlEFTKWq5LlAG3ULawHIIQhCAEIQhBCEIQghCEIAQhCEFZUc8UnpEbH+J3bRxIqnpYDkG5M6T17NTC67IvIfQZtEomlq6H5RCUiY++be1d5t6/e/8k/m8jmViqHu9YEVTaPKT21IRsifnBKV6P9uakroflEFTYfkjNlvC+m+n11PWwHIJKWcuNRa75rN/OpaqH5RAEAAAAADCSF0tNUF7NwZSGAAAAAElFTkSuQmCC",
    key = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABPUlEQVR42u3awU3DQBCF4YBohCrsAxXQAc24rFw5wMGpgCNnuuBkJAaGXa8Iu0Tff3LkzcpPfi+zM8rhAAAAAAAAAOCvuapdeLfWrXue+wq6vrQ3RNDo3NRm52n6ed2yXax9s8RyBI2SoZidl8JGD9vF1DdLLEdQ7wzF7BzD/Xikm7PPnbLEcgSNdpaL2Xk8hRvT91lq7af2ErPJcgT1milk9SdmJ3q2VLfuz/TgS/JcLEfQqHWolaM3RBBBBBFE0I46tITZQDYj2MjOcNkMImMufH9mOYIG74da+5tSdr7MIBJKfVhtn8ZyBI3SDy3J739rf5PNtn97XsdyBPXO0IfX189nuNvKDV+T+lDLWyHTLEfQf6lDWZZKtGZnqdy3VN9YjqDe/VDGuf9zmu2/dz+WIwgAAAAAAADAxfMOpDhNtClgLkoAAAAASUVORK5CYII=",
    folder = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAAA1UlEQVR42u3awQ2CMBiAUTTshAcXcRkODuUCemADZ2ALL3rBkJLwFyt930UTEsxL21gamkaSJEmS6uwwd+E8xPzA47Qt6Li3EQIqvXZu7dy7dTfuP1+GbdeSKQf06zU07WmEgIBWraGoovaGqT2iKQe0lzV0eX9eu9j7pvaIphxQKWuoN0JAQEvKfi6XK3s5oFL/h6LO5XJlLwf0b89DNyMEBAQEBAQEBAQEBAQEBAT0XfJMYTRCQEBAQEBAQEBAQECVPQ95Xw4IaFHelzPlgCRJklRrL6xvF+4Y/J69AAAAAElFTkSuQmCC",
    flag = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABJ0lEQVR42u3cuw3CMBhF4YDYKRQ0jMEyKVgmY1BAESagpGYLGoIUK0KO8sCG7zaABVKOfI9+YiGKQkTGZBX7xl3Tv37ZpgW0/rUdApR6NrHunMvuetU+adJySeUApeZQmNvr8dAulF2XhmZq91QOUOoOhWldOpbDPhfOsancUzlAuTkUzqel3QtdUjlAuTo0l3t18Pp0NYcAcSgmdeBM7P2TygH6d4fqyHmjcoBydeg+04U0I91ROUD/PofeypSfzwxUDhCH5nVJ5QA5UxjnksoBys2hZqEL3Ue6pHKAcnEoPAMoEnFJ5QDl+l1usd+cmkOA3A/N6qrKAUrdoYcdAgQIECBAgAABAgQIECBAgAABAgRobKLP5So7BAhQX/w3lsoBEpFv5gm8rjWa6BuD5gAAAABJRU5ErkJggg==",
    gift = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABP0lEQVR42u3aMW7CMBSA4bTiMpwAhl6kl/HAZXqDrh3KQE/QsTO36EIq1e2TLccoCXz/AjEm5pffk+0XhgEAgPl46HWjp9P/7cd9W79WHm9thggtnU2v3Hnf/W5P45ssZ0r9puaSkCO0lnUoz53PoN82u476vVxe3z6m5ZKQI7T0HKrNnVam5pKQI0SIEKHbOA9FZ//WdWXkuXHdq61BCDlCc+/lohrBUHmuifZkeU2h9P1t0J4Kez0hR2gp69DI65UG/pr4uZAjRIgQIUKECBGK93Ipu97P/ENPQo7QSnLo54yeBe1hd93zUSl38tqEuhyhpa9DY4z2qnH3ovTMVcgRIkSIECFChOzlYs6dBj6bIUKECBEiRIgQIUKECBEiRGjNVNcUUqcBkxkidGc5FP1voZY/z0R73UfIEQIAAN+IujsCqDc5LwAAAABJRU5ErkJggg==",
    music = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABM0lEQVR42u3buw3CQBBFUUA0QhUmIKEMmiGgEUI6ICWAwFRA6JguiIzESrD+rIU/50UW2OCrmauxVuvZTERERESGmnnqH9zk3d7wbf37+8XYKgSo71mmdueadXOj+/Ig/+2SlgM0VIfCPFQIECBAgAD9cQ6FOdU8f6dCgDj04c7lXu+6Q9bsmVDLARqLQ8WXz2PrauG6XqHlAAECBAgQIECAAAECNNA1hVhS72vQcoCm4lBsX8NZhQCN3KGm8yN056xCgCbmUNv50ZU7Wg5Q3x0K3Tm2/OOnCgGaiEOp3Sn3X69UCJA1hUZ57/nJqrlUBNd5fwjQUB1KNT/eDuSfLsWci7mj5QD9KZXfYy2f6baJ50dsfa+qO1oOUN8d+uZSqvmhQoCm4lBX80OFAImIiEjtvABmZDpKgNZ3LQAAAABJRU5ErkJggg==",
    info = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABeklEQVR42u2bMRKCMBBFo+NFLD2BFDYew9KLUHgRS25ga6EFnoCS2ltYxRl3ZEjIAmt8v4IBEt5k/+wmBOcQQgih+bTQbnBXx91/L3T7X+Y2QgBZ10rbM7dt2HOlP6h1PUXIAfQrech7R3qmiWxnIzx1faR5iZADyLqHpHca5ReqEr1EyAFktZYb6p1KnB967n9f337WeqFeIuQAspaHUr3j84mcLw1tp89LhBxAVvLQ2DVbqGLzEiEHkNVarlXuuGWEAMq0lpP555LYgfxcVCi111XbEXIAWc1DqbHudVLyJiEHEEAAAQQQQAABBBBAAI01HyqV1gAYIYD+zUPvda56mjWAUPWtxxFyAFnLQzIfrZU7fjJCAGXuIZmP/D6B9cQv2AbmH0IOoJkUvG/bf3vdR3rpKM7PI3mHkAPIuodSveRG9g4hB5DV+VBojecGzpvkvjn+wQModw91esl991Sf5F4g/gUHKPdaLrTWi/YiIwQQQgghhGL1AospWgh9o4kzAAAAAElFTkSuQmCC",
    trophy = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABhklEQVR42u2bsW3DMBBFpcDLeAKq8CIuswiLLKJSG7hNERXyBCldews3oYCcfKBE8GxSeL+xYYAUH3gfn6TFpkEIIYTepza14WmyHdjYpbX72NsMAVS6Dqme+XE2A/Lhy5TmKUoOoNJyKHhHeubXeGBH4anv6zovUXIAlZJD0jvBM8Pf59l4YF4+x/3PJ81LlBxApa7lBpEHX84mj+RzGkfJAVSXh2T+yLWUmhNGCs+dxxPJI0oOoFJzaLG3n/Lm0aDse7ae/1FyAJXiIb+xoxszBBAeepoz2hrKWrE1JWcKANWylgu1O5ese74/yq3gnQslB1ClHpJ5pJ2PLTyWSV45W+D/IYBqy6GFl1Z6LOapKeYR3lMAqA61uTrS3gW6KN6Ra8GxY4YA2mcOrVXqWfTYMUMAAQQQQOSQne7MEEAAAQQQQAY5lOsOntYPd/AAqkRtas3H7uD1kX4+ld+33hei5ACqfT/Uv7gdJQfQXjzkmSGAAEpay+XeD2liPwQQQgghhKJ6AERKX0sXUuHjAAAAAElFTkSuQmCC",
    lock = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABeUlEQVR42u2cMQ6CMBRAwXgHZ0ZPAIOLV+AWnMhNR2/A6qADnoDRmVu4UBKa1H6glQLvLwipyMv/L79AYxQRBDElYl8nPlWyca/M7e/u1pYhgEKPvS9nnunv8Tf1oXLrEiUH0NIcUu7oztSW73XKpG5douQAWopDujsmZyqLQ4d2e3bkEiUH0FLnciZ3rm/DgLTvkKu+RMkBFLpDtv6ju2N0QDtPSYYA2ngfErsTDbtvouQAAggggAACCCCAps/lpO9Mx463nUc6N6TkAPpzxNIatr0z9XW/c2+3D+F9FiUHUCh9SPr+5+Ppwpp2m6gDwmfelBxAoc7lVBwt+676UdJXhpIDaDUOlZ4upCFDAK3cobFztou2X3hyh5IDaCl9aKw7+vGcDAEEEEAAAeSxDxWGfpSTIYA25lBNhgACaJY+1JAhgHDIiTs5GQJo4w6ptTbZQHfIEEBbd6hbS6MWCqTzXijr5QAKNMT/jeVqHfbYYN02QARBrDK+QjNI6xa+iLUAAAAASUVORK5CYII=",
    star = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABoElEQVR42u2csW3DMBBF6SA7uFaZCegijUdJxkqTMhu4TeEUygQqVXuLFCEN6Az5KNmkTvT7DQFBsPRx//koipBzCKFbtCl1odf2f/zZ5b3OU20VwpB1PZdi592HA5lZInIYqoWhyM4xsPNJhTCEIQxhCEMF+pDsP104fp66ZZ7TETkM1fY89OKGLFEhDMHQtP4TGerDuA3jPlM/InIYsspQZGRq/7n372usETkMFdYmNcuxv2iS/eegnN8k3uhXGL9/rzNF5DC0FEPyPc7bCBua+kw3ehJrE5KpyBKRw9BSc7nz/3nsQ36Y2dS5Wp+JHaewQ+QwZOV5KJWlrlDfkWyOsUPkMGRtTUFjyRo7RA5D1hjSWNoaY4fIYWjpNYVUyfdAByPsEDkMWe1DY+ruzA4VwtCjMWSNHSKHodoZOlEhDMHQLMltDw0VwtCDMhTXEj788NlfY0buzXH+OlONPG/inlQih6G19SGNmYvst9OYInIYqpWhNpUZdxtTRA5DtTGk7VebqjGm9p4KYWgVmv2ONfc3ruZeh8hhCCG0Kv0BMEBqkO23kPoAAAAASUVORK5CYII=",
    masks = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABqklEQVR42u2bMXLCMBBFlUwulMou0uQKPgJFZnwBSg7ABTKTJjegpKUghalSpnTNLdJYBcvsSMiWvbbfb4RBCP7ov1lJBucQQn30lGvgt2YcAz/l7fXz0mYIQ9b1koudr2LYcVtx3YgHniUih6G5MxTKvqYrM4QhGErSlRnCEAyZYIfIYWgtDIXYOSjPV0QOQytnKLbuVAG2KiKHIeMMDXUm/XGJ67cp+rFF5DBkhSHPzrnI+4G7rj1d0t7fEjkMzWQt9+fyZNwNNK5nkHusGFrKfmgsdogchubK0LZr95EZ/+zaOvGLyfO510D9IXIYssqQZGcbYEOy8yhLB8GM1y+Rw9BMGZJ1J8RC/WD/Vqk3Tjl70OoPkcOQ9bVcrv2OZ+S9SGOGyGHIGkPfXVtmZueOkSaNGSKHoYl19/8heZ/omLivkf2byDMBZghDS1nL7UQ9kmcEIdXMEIZWWodkPfL7lFKpMyF2xqo/RA5D1hiKZUnT2OwQOQxZW8tpe34nfk8nX3YTsUPkMGSVIZUld8tU3zNpZghDS13Lxa71pmKGyGEIIYQQWrH+AcJ8WszmH4ePAAAAAElFTkSuQmCC",
    sword = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABi0lEQVR42u2asQ3CMBBFDWIZJggFFLRsQEvBDkyQHSjSsgEtBRTJBJTUbEHjQ7KJZVBC7NjvN1ZSAF/+T3c+oxRCqIsmY/mhy7r9/W1hPk9T2yEMwVBP7FwL8/1dr/vGZInIYWhgzWJn56jZWTXmc03kMEQd+oqduVV3hJ2qoZfDEHXol55N2HkQOQxRhzqxc3HUHyKHodwY6psdIoehXBj6FztEDkOpM/RvdogchlJlyMXOWa/PntghchiKnSH7fwK+jA/NDpHDUKwM2fc1kvnSkflQ7BA5DAXS1/dDJ71u9XrQjJRWfQrFDpHD0Fh6uXVhsiRMbFRYdogchsYyU/CxpAKxQ+QwFHsv9zFLkB7OwdLQ7BA5DI2FIalD7/NQ086S6MIOYYherpUdV6/m6vFKejkMZcaQfR/kY0fY8J2XSmYKGEq8l7Pvg5R1/PGdc1znJWYKGEq9DvnYEVU/siCfy0wBQ7nNFOqevmAodogchmI5D0nd2BXd6g87hCFmCmHrCTuEIYRQFnoBQ6Ce1eA+/HAAAAAASUVORK5CYII=",
    bell = "iVBORw0KGgoAAAANSUhEUgAAAEgAAABICAQAAAD/5HvMAAAA5ElEQVR42u2asQ2DMBBFCWIaFjBFdmAMZmKMNJ4gBSyQeVIkFLFyurMuBTm/3yAMMl/+X//OFl0HgA8X7wTX7fP+Pvnm68+2QhDSMHi9M6biwebzEpLF91DpnfU9no8Xks9LSNZODj3213VJ38eRrBlC5n5IrF1Gr1nzCMni5ZBUu0pkaYLK2oZkcXJI806u/NDNmEtIFr8fykgGIQhBCEIQOnk/pJ7/OKH1RUj2vx6y7r9+1T9JXkKyOD31wgpByFnLNBx5NSv5ooFaFs9DVkjn1rXn0kjWroek3OLfj+YIAeDFE4IyNQVdn0k3AAAAAElFTkSuQmCC",
    search = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAACB0lEQVR42u2aMW7CMBiF06rMXSJl4QaMHejQztyCrbfoTThJl04dyMDIDViQujCzdLEr9bW/bMcJNdb3LxYQQp78Pj3/xk1DUVRO3eTe4Gmbdv3H47SCbmubIQSVXne5zLwsE2+wnZYpLIegUnPIs+OZ6dz7q8jv79z46cajGzf9uCxhOQSVxpCysw4w0ggrrRsfjOv3I7OE5RBUylouxI4y0AkzrXyu162UreXPtd5QlrAcgv47h0LsvMlazMql5/7v97V/Wo+cS1gOQaXkUGfkTiw7pveF0R0zhKBKGNL8aeXCvcGO5k0oN74/l99bGOxiOQRdaw5ZewVBNjKr1TVfYn+E5RBUCkO+13/PzJ3Y0n08ZghB185QKH+mPm/ADCGolrXcvRsPEz9IK3nEDCHo2hjSXv/V9SOzCz3IyY255xewHIJKySHv5bmMQ3t965yd34c7M0MIqoQha+/ZM9QZLIXK59pR7qPMMkMIqq0faiQnZhZLgVJ29LX/f2ifmXdYDkEXruQzp42RI6mluaPn7U6ylxHbH2E5BJXGUKifGVqeCes+c3kdyxKWQ1Cpa7lfnk1katOnPdhBWFpErvGwHIJKzaHUnAoyGFgrDs0lLIegUnMoOadSvxdg6WCwhOUQVAtDozEYyRKWQ1Bta7mxK7TGs/YWsByCYCiuz2JfDkEURVVRX9vBhaIchasgAAAAAElFTkSuQmCC",
    dashboard = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAAB+ElEQVR42u2cMXKDMBBFcSYnSMMZ0tCSIgW3yCV8BVe+gg+UIgVu3fgMNJwhDXKxYb2SEINE3m8oEGv+6P9Z7XqHqgIALMHBWvDZxwX++dgm7svedghCuePV0vixjYzcz2t+rbhIDkK5eMhp/DxpvIsMXE/Pn0S+cd75in3j9rmXkByEcslD3cLA7nnnxdM1zDuDEfeC5CCUuYdS49yGecVhnK5v1Xw+k/kIyUFoKw/JM5wvNA/U4n4d+GIjOwShQvPQsNA7oXFSeQfJQSj3s9yQ+IeHQM9oZzokB6H/Ug+l8uKI5CCUqYcePeKpLmqmuuhdqW8qow76nq6X63xvoQv0hss/dxGX3jaEcs1DN6UnYHnobqwbhMd8cUNyECrEQzIfSbiesswvGv7ME/RpXpw5BQiVUg9pMznWrI7lsdhZHysukoPQ1h6S82yhMzmPM1w7n3eOC2eImPWBUCl5qNO8oUD2nhsjrqyvfHsKDZKDUGFnudj/cawzmxbXt/fNrA+ESvHQWgj1ju/MEJKD0N49FJt3fNcjOQjl5qFQzdfsEITwUJJ8EZtH2CEI7cVDWv3hO6/g7muzPnWgp2olLr1tCOXuodA8Mix8PjYukoNQLh7SZn185wpk3rFmfZLFRXIQ2gYH34W+37Kyvl21dlwkByEAQFH4BYCNgTdS0xhZAAAAAElFTkSuQmCC",
    terminal = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABm0lEQVR42u2cO47CMBRFAbEH1kCXikxBQTc7oWYP2QB19jALoJtiCiaVO68hHS0dTR4SVt7YgjF2knMbo3yIr3yPXmxkZjOEEEIonebaie05747/fPQfX4xthDCUu5YaO1X5eHz1zw9un7zPyIdzP0tEDkOpGRLtIj94/eR9d5bLfpaIHIZSMaTVH9F35I4Yz/mDw96JyGEo8zqkZbx5cwc3XWsD6xeRw1CuDKWSMPtJ5DA0UIaspz4UXVtH7mhLHcLQyOpQ4aw9yFy/YoQwNHGGjMOGb360c+rD/k11ichhaOh1SOYpx649KOzVjBCGYOglloxzHSOEIRj6e34kspHYsUQOQwNlSGNh46wp2MhrC1cih6GBMdR62HF/t6k817/KLJHD0NjWFArP2oHL2lp5N5P6coEhDI2EIRv4BXUga01gPWoYIQxNdE0h9jsakcMQhjCEoWnXoX0mHb4QOQxlytB9P6jsAS8f1wxC97FeI7Njuvbr1+k3kcNQJnVIYykXaewQOQwl0tx3QW7/TaKxQ+QwhBBCCE1QN4VpQ2UgSbVAAAAAAElFTkSuQmCC",
    robot = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAAB10lEQVR42u2boW7DMBCG22loMLDaGzQ8A6V9huLysfK+wdh48d5g0uhAx5s3mAKroeERZ1Jvss5O4uTcfT+xYqexf/n/dZdzOpsBAPpgnnqC1fHy+v0h7Xw317ZDELKO29TeeazEwDGtl5AchHL3kPTORt5QpfUSkoPQtcShMrKfHYIQHrrEybVL19ainx2C0H/1kKwRaHjr+bzYXA/JQWhkzGO986dGoKAQ1+fIBT5/xHkJyUHIWhxSawSpEVmDQHIQsprLda0F1D0XWCI5CGWay40dfzSvnQJzOyQHoanjUGzN4GXgBYXGnZUnt0NyEJrKQzLulJHeKUTN4KD8fiuuD6LfN/++ErUJ4SUkByEr70NLJceSml97xn3YKM99cm0jxtdK/ENyELJWU2g83tr2rCF0rTXUSA5CmXmozZkWQsNtrrULjDsSO6W/YYcglLmHQuPEa+T9Pm8sAr3TIDkIZeKhr8Q5meaNs6hVIDkIWffQb41Y+aanUXK+rigCn9OO+86JkByEpo5DoV4aGqEe5IwVQsagfnPanhvtK9veQXIQsvY+5NP6vWu/B1qA733nzrWfSA5CmcchGY/Gyu1i4w+Sg5B1D0kvjQX+gwchAAAAAHjxA9vIYiKgjSLnAAAAAElFTkSuQmCC",
    eye = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABw0lEQVR42u2bTW7CMBCF3Yo9F4nYgpSehBv0QBU36EVaS+k28kVyg27iSkx5HZsf4dDv20SExM6IeXozA4QAAAAAAADwP3m69QYvw/Hrz91t93t+tE+IgFpndW2NWPZbc8K5/lKNkXIEtBQfytqxGunn48a5f5yP0Zx//7pMS6QcAbXqQ9ZvsnZez9x4o7S2Pe1XpZoi5QioNR+yfuP5zMd8TIUPoNaz65T6EylHQK1oyGpH+c2hUhuqhrP3WWKhlkg5Arp3Lad8R2kg57TS2uhoxa4TxL6dnVEMp7VEyhFQK/2Q9RGlHZvjqu85iPU7MVPIWsrvr519SDkCunctp2q30aml8n1vZj43OX1RL66z2twLLannIeUIqBUfGo2PRGehybxOlQ+itBmMdkg5AmpVQz99xXBcS/3q9cXsOYkaLTkzg+T0Y53jV/RDBNSaDykt9UJLtvaaRP+ydnxL1W6hUDukHAG1VstZYvhbS8pXusL+yNMOKUdArc8UFOr3CcpfYuUDqDmbmjHwHSsBLU1DwelXPC2UkpwZAylHQI+iIc+fzqXWb0g5Alq6hjxN1XKt/xWRcgQEAAAAAAAAALAAvgHB1nhpfm5hNgAAAABJRU5ErkJggg==",
    gear = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAACcUlEQVR42u1bsVLCQBA9HCtnKBlKhp4ilbEgrVT+Ad9h5w/4Hf6BlamcwQKtUthnKDOUmaG28M4Znqx7AaMbeNscyYUlb/Ieb/cOnGMwGIdEr63E0+XP8y9X7Xzu2bE9IQKyHudtaec2/RyHMF+FF8t2tETKEZB1DaG/SBqY+HHsx9KPl+GCdLeWYvOTcgTUNQ0Fbl+nMAGcD/6D2sEoGuaP1RIpR0DW+iGszW5g/tmPteI/Urwr/vXox/vXOC2RcgRkRUPoC3eCJsZwXLZ0ow9+zBUtkXIEZLWWKxuej421Mj8g5Qiooxr6+p73fpRALSdpB33pTdHEALS08eMIar2ctRwBdUxD2v6OpJ2gmSfgfohQGyZuW5PrSH+aLlnLEZBtDUnrYxPFf4J2Ks03fP48HKfb+VfgRxO3+36k9TpSjoD+S0PSGoLW/4wb9vy4D1SAVqR+aY7+JOwvkXIEZG1NoRQ4PThwTQH7rSzdfd0G+qK+264Fc1KOgIxryCn9ymDPDxb3VH3UcNyH44KUIyDjGgp7m0PQyrqlGxlBPyRppyblCMhW9CR/cNDLJ6CpUGNdgMawL5Ii5M0gTyVcXwh5uaZAQNY0pNVcc8EvJC1JMYPjSvCfReRaBSlHQNb7ISmwtgramiv900qpzWo+IQLquA+h/8yghqv/6Aab+hEpR0BWfWgjnB8K19UNNeJ+SZukHAFZ74cymF8I78sETfThfAHzCfshAjoyH8K9UAf7OdLv4TQ/KYT3S/n5HzwC6not901LTuA2aC2LrNWi85NyBNSxWq5paL8/2NdfSDkCOhUNoZZUX+MTIiAGg3HK8QEuzqqs4h1iOgAAAABJRU5ErkJggg==",
    coins = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAACQUlEQVR42u2cPW7CQBSEnSg9tencwQmIRArLpW9Ah5RTpM09kDiJRZFIcALcORWuc4MU2S0yYfL8I6Jda16zssUaRp6P9+OEJFEoFGPi7tZv8HQctu/tcdi++6ndIQkKPR5uzcx2NfBCx2FsyXISFBtDjJmFO173vF7j1oW7Tk3YYizJchIUC0OeHcZMA2tGWPFxIe9T4InV3yzJchIUWx5KCTsWMxhzwtTZrcvkJ6tbwpIsJ0GxMTSD46wjMywuxvU9a7UsJ0ETYagmfc9YlubkfCXLSVCkDFkz6l1yvS/Ken4gZM/Xcq1bD27NZTkJioQhnB1gHzQj+97d+gkMpPC6luw/wHFusCPLSVBoDCE7hZFXGqMmK+F1VUdmujIny0lQKAx5dl5W173P5m6s/7mQWUFBzqfASivLSVAkDGHeKQkzzchZAbKFczartlMtJ0Gx9UPZSEYSo8az+iBW27WynAQFzpCfsz0bTDU9GcGoeuYZ9UMSFFse2sH3/xJYsvJUA3mpJsx0zTN+38fpe9Xf+khQqAwVxPt9e/y+tdlQdmQ5CQqNoQpYWhv5xQc+D9oYNRl7dro/Xd+n/32QoNhquYr0Rdj3WDPqrnlqf+rGiiwnQaEy5D396tYz9EVjA/PNBljb6w5JUOQM5cCOnyGUxoyga+S6QxI0rfj1ewr4rDUlDGFYfZEVY2s4WU6CQmGIsZSQfofNCpJ/ZkeWk6DQGEKWWHjGDkbNNnTOJstJUOwMjWXsVqzIchKkUCgmEV+cjI8n7NvvVAAAAABJRU5ErkJggg==",
    chevron = "iVBORw0KGgoAAAANSUhEUgAAAGgAAABoCAQAAAC3FX0qAAABSklEQVR42u2YOxKCMBRFg+MmrFgGKdwMLszVWOAKqKmyDSud4cEbSCCQxHM6P2DucM88E2MAAAAAAAAAAPyptA/u3fz7L3vsAn3XcSntCREoda5aZx+NckV3jEuh66ByBDrLIdnZVruiievS1nVQOQKdPYckvXjdRnJJc6encgTK3CHNqb1cWnLHie/fqByBEnXo1/1u7IY2D7a6FOrOd3nPN/shAqU5hzSXbOBckveV7lhPd6gcgXL5LxfqkpUumfF9pDtOuZ/mjjZ/qByBTqIK3bfICq+dH7HcoXIESv1MwXcuObPOtaX9zuT3qRyBMnVorUtupTO+ZwVUjkClOOTr0iCuq+e3SZvdoXIEys2hJZdq4Yx0adjZHSpHoNTPFELPHuqD3KFyBCrFIc0lE9kdKkeg0hySLk3++/GECAQAAAAAAAAA8L98AH0FcDjSICXDAAAAAElFTkSuQmCC",
}

local LOGO_COLORS = {rgb(239,226,245), rgb(185,134,221), rgb(150,75,213), rgb(129,44,211), rgb(114,27,208), rgb(91,22,180), rgb(74,19,159), rgb(58,17,137)}
local LOGO = "15,3,1,6,2;16,3,1,7,2;17,3,1,5,1;14,4,1,6,2;15,4,1,1,3;16,4,1,4,3;17,4,1,6,3;18,4,1,5,1;13,5,1,6,2;14,5,2,1,3;16,5,2,4,3;18,5,1,6,3;19,5,1,5,1;12,6,1,6,2;13,6,3,1,3;16,6,3,4,3;19,6,1,7,3;20,6,1,5,1;11,7,1,8,2;12,7,3,1,3;15,7,1,2,3;16,7,1,3,3;17,7,3,4,3;20,7,1,7,2;10,8,1,7,1;11,8,1,6,3;12,8,1,2,3;13,8,2,1,3;15,8,1,2,3;16,8,2,3,3;18,8,1,5,3;19,8,1,7,3;20,8,1,8,3;10,9,1,8,2;11,9,1,3,3;12,9,1,2,3;13,9,1,1,3;14,9,1,2,3;15,9,3,3,3;18,9,1,6,3;19,9,1,4,3;20,9,1,8,3;21,9,1,8,2;6,10,1,7,1;7,10,1,7,3;8,10,1,6,3;9,10,1,6,2;10,10,1,7,2;11,10,3,3,3;14,10,3,5,3;17,10,2,6,3;19,10,1,3,3;20,10,1,8,3;21,10,1,8,2;22,10,1,6,2;23,10,1,6,3;24,10,1,7,3;25,10,1,6,1;6,11,1,7,1;7,11,2,2,3;9,11,1,3,3;10,11,1,8,3;11,11,1,4,3;12,11,1,5,3;13,11,1,3,3;14,11,3,2,3;17,11,1,3,3;18,11,1,7,3;19,11,1,5,3;20,11,2,8,3;22,11,1,2,3;23,11,1,1,3;24,11,1,4,3;25,11,1,6,1;6,12,1,7,1;7,12,1,2,3;8,12,1,1,3;9,12,1,2,3;10,12,1,8,3;11,12,1,5,3;12,12,1,7,3;13,12,5,1,3;18,12,1,3,3;19,12,1,7,3;20,12,1,8,3;21,12,1,3,3;22,12,1,1,3;23,12,1,2,3;24,12,1,6,3;25,12,1,6,1;6,13,1,7,1;7,13,1,3,3;8,13,1,1,3;9,13,1,2,3;10,13,1,5,3;11,13,1,6,3;12,13,1,7,3;13,13,2,1,3;15,13,2,3,3;17,13,2,1,3;19,13,1,8,3;20,13,1,3,3;21,13,2,2,3;23,13,1,3,3;24,13,1,6,3;25,13,1,6,1;6,14,1,7,1;7,14,1,4,3;8,14,1,2,3;9,14,1,3,3;10,14,1,4,3;11,14,1,5,3;12,14,1,7,3;13,14,2,1,3;15,14,2,2,3;17,14,2,1,3;19,14,1,8,3;20,14,1,4,3;21,14,1,3,3;22,14,1,4,3;23,14,1,5,3;24,14,1,8,2;7,15,1,8,3;8,15,1,4,3;9,15,1,2,3;10,15,2,4,3;12,15,1,7,3;13,15,5,1,3;18,15,1,3,3;19,15,1,5,3;20,15,2,4,3;22,15,1,5,3;23,15,1,7,3;24,15,1,7,1;7,16,1,8,2;8,16,1,6,3;9,16,1,3,3;10,16,2,4,3;12,16,1,7,3;13,16,2,1,3;15,16,2,3,3;17,16,1,1,3;18,16,1,2,3;19,16,1,5,3;20,16,1,4,3;21,16,1,7,3;22,16,1,6,3;23,16,1,8,3;7,17,1,7,1;8,17,1,8,3;9,17,1,5,3;10,17,1,3,3;11,17,1,4,3;12,17,1,7,3;13,17,2,1,3;15,17,1,8,3;16,17,1,7,3;17,17,2,1,3;19,17,1,7,3;20,17,2,5,3;22,17,1,7,3;23,17,1,6,2;8,18,1,7,2;9,18,1,6,3;10,18,2,3,3;12,18,1,7,3;13,18,2,1,3;15,18,2,2,3;17,18,2,1,3;19,18,1,7,3;20,18,2,6,3;22,18,2,2,3;24,18,1,4,3;25,18,1,6,1;8,19,1,5,1;9,19,1,8,3;10,19,1,5,3;11,19,1,3,3;12,19,1,7,3;13,19,5,1,3;18,19,1,3,3;19,19,1,5,3;20,19,1,6,3;21,19,1,4,3;22,19,1,1,3;23,19,1,2,3;24,19,1,4,3;25,19,1,7,1;7,20,1,7,2;8,20,1,2,3;9,20,1,3,3;10,20,1,6,3;11,20,2,5,3;13,20,5,3,3;18,20,1,5,3;19,20,1,6,3;20,20,1,4,3;21,20,3,3,3;24,20,1,5,3;25,20,1,7,1;7,21,1,8,3;8,21,2,2,3;10,21,1,3,3;11,21,1,6,3;12,21,1,4,3;13,21,1,7,3;14,21,3,4,3;17,21,2,6,3;19,21,1,8,3;20,21,1,3,3;21,21,1,6,3;22,21,1,7,3;23,21,1,5,3;24,21,1,7,3;25,21,1,6,1;7,22,1,7,2;8,22,1,6,3;9,22,1,3,3;10,22,1,4,3;11,22,1,5,3;12,22,2,6,3;14,22,1,2,3;15,22,2,3,3;17,22,1,5,3;18,22,2,8,3;20,22,1,5,3;21,22,1,7,3;22,22,1,5,3;23,22,1,7,3;24,22,1,6,2;8,23,1,7,2;9,23,1,7,3;10,23,2,6,3;12,23,1,7,3;13,23,1,5,3;14,23,1,3,3;15,23,1,2,3;16,23,1,3,3;17,23,2,6,3;19,23,1,8,3;20,23,1,7,3;21,23,1,5,3;22,23,1,7,3;23,23,1,7,2;9,24,1,6,1;10,24,3,8,3;13,24,1,5,3;14,24,1,4,3;15,24,1,2,3;16,24,1,4,3;17,24,1,7,3;18,24,1,5,3;19,24,3,8,3;22,24,1,7,2;10,25,1,6,1;11,25,1,5,1;12,25,1,7,2;13,25,1,6,3;14,25,1,5,3;15,25,1,4,3;16,25,1,7,3;17,25,1,6,3;18,25,1,7,3;19,25,1,7,2;20,25,2,6,1;13,26,1,7,2;14,26,1,7,3;15,26,1,5,3;16,26,2,7,3;18,26,1,7,2;14,27,1,5,1;15,27,2,8,3;17,27,1,5,1"

---------------------------------------------------------------- помощники
local function make(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parent
    return object
end

local motion = {on = true, speed = 1}
local function tween(object, seconds, goal, style, direction)
    if not motion.on then
        for key, value in pairs(goal) do object[key] = value end
        return
    end
    TweenService:Create(object, TweenInfo.new(seconds / motion.speed, style or Enum.EasingStyle.Quint,
        direction or Enum.EasingDirection.Out), goal):Play()
end

local function holder(size, parent, props)
    props = props or {}
    props.BackgroundTransparency = 1
    props.Size = UDim2.fromOffset(size, size)
    props.AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
    props.Position = props.Position or UDim2.fromScale(0.5, 0.5)
    return make("Frame", props, parent)
end

local function cell(parent, grid, x, y, w, h, color, transparency)
    return make("Frame", {BorderSizePixel = 0, BackgroundColor3 = color,
        BackgroundTransparency = transparency or 0, ZIndex = parent.ZIndex,
        Position = UDim2.fromScale(x / grid, y / grid),
        Size = UDim2.new(w / grid, 0.3, h / grid, 0.3)}, parent)
end

-- иконка перекрашивается под тему: от исходника берётся только яркость
local stored = {}
local function pngAsset(name, data)
    if stored[name] ~= nil then return stored[name] or nil end
    local env = (getgenv and getgenv()) or _G
    local load = env.getcustomasset or env.getsynasset or getcustomasset or getsynasset
    local ok, result = pcall(function()
        local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local bytes, value, bits = {}, 0, 0
        for char in string.gmatch(data, "[%w+/]") do
            value = value * 64 + string.find(alphabet, char, 1, true) - 1
            bits += 6
            if bits >= 8 then
                bits -= 8
                table.insert(bytes, string.char(math.floor(value / 2 ^ bits)))
                value %= 2 ^ bits
            end
        end
        local path = "BollGen4_" .. name .. "_1.png"
        writefile(path, table.concat(bytes))
        return load(path)
    end)
    stored[name] = ok and result or false
    return stored[name] or nil
end

local function icon(name, size, parent, props)
    local key = ICONS[name] and name or "star"
    local frame = holder(size, parent, props)
    local asset = pngAsset(key, ICONS[key])
    local art
    if asset then
        art = make("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
            ZIndex = frame.ZIndex, Image = asset}, frame)
    else
        -- инжектор без getcustomasset: показываем первую букву
        art = make("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = frame.ZIndex,
            Text = string.upper(string.sub(key, 1, 1)), Font = Enum.Font.Arcade, TextSize = size}, frame)
    end
    return frame, function(color)
        art[asset and "ImageColor3" or "TextColor3"] = color
    end
end

local function logo(size, parent)
    local frame = holder(size, parent)
    local asset = pngAsset("logo", LOGO_PNG)
    if asset then
        make("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = asset}, frame)
        return frame
    end
    for x, y, w, c, glow in string.gmatch(LOGO, "(%d+),(%d+),(%d+),(%d+),(%d+)") do
        cell(frame, 32, tonumber(x), tonumber(y), tonumber(w), 1, LOGO_COLORS[tonumber(c)],
            glow == "1" and 0.72 or glow == "2" and 0.42 or 0)
    end
    return frame
end

-- картинка откуда угодно: номер ассета, rbxassetid://, https-ссылка,
-- файл из папки инжектора или имя встроенной иконки
local cached = {}
local function assetOf(source)
    if type(source) == "number" then return "rbxassetid://" .. source end
    if type(source) ~= "string" or source == "" then return nil end
    if string.match(source, "^%d+$") then return "rbxassetid://" .. source end
    if string.match(source, "^rbx") then return source end
    if cached[source] then return cached[source] end
    local env = (getgenv and getgenv()) or _G
    local load = env.getcustomasset or env.getsynasset or getcustomasset or getsynasset
    if not load then return nil end
    local ok, result = pcall(function()
        if not string.match(source, "^https?://") then return load(source) end
        local sum = 0
        for i = 1, #source do sum = (sum * 31 + string.byte(source, i)) % 2147483647 end
        local path = "BollGen4_" .. sum .. ".png"
        if not (isfile and isfile(path)) then writefile(path, game:HttpGet(source)) end
        return load(path)
    end)
    if ok then
        cached[source] = result
        return result
    end
    warn("[Boll UI] картинка не загрузилась: " .. source)
    return nil
end

-- своя картинка или пиксельная иконка; свои картинки не перекрашиваются
local function picture(source, size, parent, props)
    if source == nil or ICONS[source] then return icon(source, size, parent, props) end
    local frame = holder(size, parent, props)
    local image = make("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        ScaleType = Enum.ScaleType.Fit, ZIndex = frame.ZIndex, Image = ""}, frame)
    task.spawn(function() image.Image = assetOf(source) or "" end)
    return frame, function() end
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function call(callback, ...)
    if callback then task.spawn(callback, ...) end
end

---------------------------------------------------------------- фирменная загрузка
local function splash(gui, title, done)
    local random = Random.new()
    local colors = {rgb(232,72,84), rgb(88,204,92), rgb(246,198,52), rgb(142,92,232)}
    local color = colors[random:NextInteger(1, #colors)]
    local dark = rgb(14, 14, 30)

    local splashGui = make("ScreenGui", {Name = "BollGen4Loading", IgnoreGuiInset = true,
        ResetOnSpawn = false, DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, gui.Parent)
    local screen = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, splashGui)
    gui.Destroying:Connect(function() splashGui:Destroy() end)

    local width = screen.AbsoluteSize.X > 0 and screen.AbsoluteSize.X or 800
    local size = math.floor(math.clamp(width / 11, 30, 60))
    local box = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size * 9, size * 2)}, screen)
    local zoom = make("UIScale", {Scale = 0.3}, box)

    local function words(value, textSize, y)
        local item = make("TextLabel", {BackgroundTransparency = 1, Text = value, Font = Enum.Font.Arcade,
            TextSize = textSize, TextColor3 = WHITE, TextTransparency = 1, ZIndex = 3,
            Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0.5)}, box)
        make("UIGradient", {Rotation = 90, Color = ColorSequence.new(color:Lerp(WHITE, 0.45), color)}, item)
        local edge = make("UIStroke", {Color = dark, Thickness = textSize > 24 and 4 or 2, Transparency = 1}, item)
        tween(item, 0.5, {TextTransparency = 0})
        tween(edge, 0.5, {Transparency = 0})
        return item
    end

    local function block(x, y, w, h, tint)
        return make("Frame", {BorderSizePixel = 0, BackgroundColor3 = tint, ZIndex = 2,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0, y),
            Size = UDim2.fromOffset(w, h)}, screen)
    end

    task.spawn(function()
        local ok, err = pcall(function()
            words(title, size, 0)
            local caption = words("loading...", math.floor(size * 0.3), 0.55)
            tween(zoom, 0.6, {Scale = 1}, Enum.EasingStyle.Back)
            task.wait(1.6)

            caption.Visible = false
            tween(box, 0.25, {Position = UDim2.new(0.5, 0, 0.5, 34)})
            task.wait(0.25)
            tween(box, 0.32, {Position = UDim2.new(0.5, 0, 0, size * 0.4)},
                Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.wait(0.32)

            local cracks = {}
            for _, side in ipairs({-1, -0.45, 0, 0.45, 1}) do
                local x, y = side * size * 2.2, 2
                for _ = 1, 9 do
                    table.insert(cracks, block(x, y, 7, 11, dark))
                    x += side * 9 + random:NextInteger(-7, 7)
                    y += 9
                end
            end
            for i = 1, 36 do
                local x = random:NextInteger(-size * 3, size * 3)
                local edge = random:NextInteger(6, 16)
                local piece = block(x, random:NextInteger(0, 14), edge, edge,
                    i % 3 == 0 and color or rgb(122, 96, 82))
                tween(piece, random:NextNumber(0.7, 1.1), {Rotation = random:NextInteger(-200, 200),
                    Position = UDim2.new(0.5, x + random:NextInteger(-90, 90), 1, 40)},
                    Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end
            tween(box, 0.2, {Position = UDim2.new(0.5, 0, 0, -size * 3)})
            for _, shift in ipairs({12, -10, 7, -4, 0}) do
                screen.Position = UDim2.fromOffset(0, shift)
                task.wait(0.05)
            end
            task.wait(0.5)
            for _, piece in ipairs(cracks) do tween(piece, 0.35, {BackgroundTransparency = 1}) end
            task.wait(0.45)
        end)
        if not ok then warn("[Boll UI] loading: " .. tostring(err)) end
        splashGui:Destroy()
        if gui.Parent then done() end
    end)
end

---------------------------------------------------------------- окно
-- свои функции: сначала Boll:Ignite(), потом Boll:CreateWindow(...)
function Boll:Ignite()
    self._ignited = true
    return self
end

function Boll:CreateWindow(options)
    self._ignited = true
    options = options or {}
    local env = (getgenv and getgenv()) or _G
    if env.BollGen4 then pcall(function() env.BollGen4:Destroy() end) end

    local window = {Tabs = {}}
    local theme = THEMES[options.Theme] or THEMES.Midnight
    local painted, refreshers, connections, keybinds = {}, {}, {}, {}
    local flags, widgets = {}, {}
    local folder = "BollGen4_" .. tostring(options.ConfigName or options.Name or "config"):gsub("[^%w_%-]", "_")
    local gui

    local function corners(value) return UDim.new(0, theme.pixel and math.min(value, 8) or value) end
    local function thick(value) return theme.pixel and value + 1 or value end

    -- цвет по ключу темы, чтобы тема менялась на лету
    local function paint(object, property, key)
        object[property] = theme[key]
        table.insert(painted, {object, property, key})
        return object
    end
    local function box(class, key, radius, props, parent)
        props.BorderSizePixel = 0
        local object = paint(make(class, props, parent), "BackgroundColor3", key)
        local corner = make("UICorner", {CornerRadius = corners(radius)}, object)
        table.insert(painted, {corner, "CornerRadius", radius = radius})
        return object
    end
    local function frameLine(object, thickness, transparency)
        local line = make("UIStroke", {Thickness = thick(thickness or 1), Transparency = transparency or 0.2,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, object)
        paint(line, "Color", "line")
        table.insert(painted, {line, "Thickness", thick = thickness or 1})
        return line
    end
    local function label(text, size, key, parent, props)
        props = props or {}
        props.BackgroundTransparency, props.Text, props.TextSize = 1, tostring(text or ""), size
        props.Font = props.Font or Enum.Font.GothamMedium
        props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
        props.Size = props.Size or UDim2.fromScale(1, 1)
        return paint(make("TextLabel", props, parent), "TextColor3", key)
    end

    local host = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
    gui = make("ScreenGui", {Name = "BollGen4", ResetOnSpawn = false, DisplayOrder = 50,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, host)
    local root = make("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIDTH, HEIGHT), Visible = false}, gui)
    local scale = make("UIScale", {}, root)
    local view = workspace.CurrentCamera.ViewportSize
    local fit = math.clamp(math.min((view.X - 24) / WIDTH, (view.Y - 24) / HEIGHT), 0.4, 1)

    -- верхняя панель: крестик и капсула вкладок
    local top = make("Frame", {BackgroundTransparency = 1, Active = true, Size = UDim2.new(1, 0, 0, 56)}, root)
    make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center}, top)
    local badge = box("Frame", "panel", 27, {Active = true, Size = UDim2.fromOffset(54, 54), LayoutOrder = 1}, top)
    frameLine(badge, 2)
    local logoSource = options.Logo
    local logoSpots = {}
    local function mark(size, parent, position)
        local spot = {size = size, parent = parent, position = position}
        local function draw()
            if spot.frame then spot.frame:Destroy() end
            if logoSource then
                spot.frame = picture(logoSource, size, parent)
            else
                spot.frame = logo(size, parent)
            end
            if position then spot.frame.Position = position end
        end
        spot.draw = draw
        table.insert(logoSpots, spot)
        draw()
        return spot
    end
    mark(44, badge)
    local close = box("TextButton", "panel", 27, {Size = UDim2.fromOffset(54, 54), LayoutOrder = 2,
        Text = "×", TextSize = 30, Font = Enum.Font.Gotham, AutoButtonColor = false}, top)
    paint(close, "TextColor3", "text")
    frameLine(close)
    local dock = box("ScrollingFrame", "panel", 27, {Size = UDim2.fromOffset(62, 54), LayoutOrder = 3,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
        ScrollingDirection = Enum.ScrollingDirection.X}, top)
    frameLine(dock)
    make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}, dock)
    make("UIPadding", {PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, dock)

    -- плашки: пинг и FPS слева, время и сессия справа
    local function pill(x, anchor, width)
        local object = box("Frame", "panel", 10, {AnchorPoint = Vector2.new(anchor, 0),
            Position = UDim2.new(anchor, x, 0, 62), Size = UDim2.fromOffset(width, 20)}, root)
        frameLine(object)
        return label("...", 11, "text", object, {TextXAlignment = Enum.TextXAlignment.Center})
    end
    local ping, fps = pill(0, 0, 70), pill(76, 0, 64)
    local clock, session = pill(-76, 1, 64), pill(0, 1, 70)

    local frames, elapsed, born = 0, 0, os.clock()
    table.insert(connections, RunService.RenderStepped:Connect(function(dt)
        frames += 1
        elapsed += dt
        if elapsed < 0.5 then return end
        local ok, seconds = pcall(function() return Players.LocalPlayer:GetNetworkPing() end)
        ping.Text = ok and math.floor(seconds * 1000) .. " ms" or "— ms"
        fps.Text = math.floor(frames / elapsed + 0.5) .. " FPS"
        clock.Text = os.date("%H:%M")
        local minutes = math.floor((os.clock() - born) / 60)
        session.Text = math.floor(minutes / 60) .. "h " .. minutes % 60 .. "m"
        frames, elapsed = 0, 0
    end))

    -- основная панель
    local panel = box("Frame", "bg", 18, {Position = UDim2.fromOffset(0, 88), BackgroundTransparency = 0.04,
        Size = UDim2.new(1, 0, 1, -88), ClipsDescendants = true, Active = true}, root)
    frameLine(panel, 2, 0)

    local chip = box("Frame", "accent", 14, {Position = UDim2.fromOffset(12, 10),
        Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X}, panel)
    make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}, chip)
    make("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14)}, chip)
    local chipText = make("TextLabel", {BackgroundTransparency = 1, Text = "", TextSize = 14,
        TextColor3 = WHITE, Font = Enum.Font.GothamBold, LayoutOrder = 2,
        Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X}, chip)
    local chipIcon
    local brand = make("Frame", {BackgroundTransparency = 1, Position = UDim2.new(1, -256, 0, 10),
        Size = UDim2.fromOffset(242, 34)}, panel)
    make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center}, brand)
    local brandText = label(options.Name or "Boll UI", 13, "muted", brand,
        {Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2})
    local brandIcon
    function window:SetIcon(source)
        if brandIcon then brandIcon:Destroy() end
        brandIcon = source and picture(source, 24, brand, {LayoutOrder = 1}) or nil
    end
    function window:SetName(name) brandText.Text = tostring(name) end
    function window:SetLogo(source)
        logoSource = source
        for i = #logoSpots, 1, -1 do
            if logoSpots[i].parent:IsDescendantOf(gui) then logoSpots[i].draw() else table.remove(logoSpots, i) end
        end
    end
    window:SetIcon(options.Icon)

    -- нижние кнопки (появляются после window:AddAction)
    local actions = make("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        Position = UDim2.new(0, 12, 1, -46), Size = UDim2.new(1, -24, 0, 36), ScrollBarThickness = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
        ScrollingDirection = Enum.ScrollingDirection.X}, panel)
    make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder}, actions)
    make("UIPadding", {PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2)}, actions)

    local function pageSize()
        return UDim2.new(1, -20, 1, actions.Visible and -108 or -62)
    end

    local opener = box("TextButton", "panel", 27, {Text = "", Visible = false, AutoButtonColor = false,
        Position = UDim2.new(0, 16, 0.5, -27), Size = UDim2.fromOffset(54, 54)}, gui)
    frameLine(opener, 2, 0)
    mark(44, opener)

    local open, stamp, loading = true, 0, true
    local toggleImpl
    function window:Toggle()
        if loading then return end
        open = not open
        stamp += 1
        toggleImpl(open, stamp)
    end
    close.Activated:Connect(function() window:Toggle() end)

    -- перетаскивание и ползунки
    local drag, slide, travelled = nil, nil, 0
    local glide, home = {}, root.Position
    -- окно не прыгает за пальцем, а мягко догоняет его (одинаково при любом FPS)
    table.insert(connections, RunService.RenderStepped:Connect(function(dt)
        local alpha = motion.on and 1 - math.exp(-dt * 22 * motion.speed) or 1
        for target, s in pairs(glide) do
            s.x += (s.gx - s.x) * alpha
            s.y += (s.gy - s.y) * alpha
            if math.abs(s.gx - s.x) < 0.5 and math.abs(s.gy - s.y) < 0.5 then
                s.x, s.y = s.gx, s.gy
                glide[target] = nil
            end
            target.Position = UDim2.new(s.sx, math.floor(s.x + 0.5), s.sy, math.floor(s.y + 0.5))
        end
    end))
    local function startDrag(handle, target)
        handle.InputBegan:Connect(function(input)
            if isPress(input) then
                drag = {input = input, from = input.Position, start = target.Position, target = target}
                travelled = 0
            end
        end)
    end
    startDrag(badge, root)
    startDrag(opener, opener)
    opener.Activated:Connect(function()
        if travelled < 8 then window:Toggle() end
    end)

    -- меню плавно втягивается в круглую кнопку и вылетает из неё
    function toggleImpl(show, mine)
        glide[root] = nil
        local spot = opener.Position + UDim2.fromOffset(27, 27)
        local style = Enum.EasingStyle.Quint
        if show then
            if not root.Visible then
                root.Position, scale.Scale = spot, 0.08
            end
            root.Visible, opener.Visible = true, false
            tween(root, 0.55, {Position = home}, style)
            tween(scale, 0.55, {Scale = fit}, style)
        else
            tween(root, 0.4, {Position = spot}, style, Enum.EasingDirection.InOut)
            tween(scale, 0.4, {Scale = 0.08}, style, Enum.EasingDirection.InOut)
            task.delay(0.38 / motion.speed, function()
                if mine ~= stamp then return end
                root.Visible, opener.Visible = false, true
                local pop = opener:FindFirstChildOfClass("UIScale") or make("UIScale", {}, opener)
                pop.Scale = 0.4
                tween(pop, 0.4, {Scale = 1}, Enum.EasingStyle.Back)
            end)
        end
    end

    local listening
    table.insert(connections, UIS.InputChanged:Connect(function(input)
        local mouse = input.UserInputType == Enum.UserInputType.MouseMovement
        if not mouse and input.UserInputType ~= Enum.UserInputType.Touch then return end
        if slide then
            if mouse or input == slide.input then slide.move(input.Position) end
        elseif drag and (mouse or input == drag.input) then
            local d = input.Position - drag.from
            travelled = math.max(travelled, d.Magnitude)
            local start, target = drag.start, drag.target
            local gx, gy = start.X.Offset + d.X, start.Y.Offset + d.Y
            local s = glide[target]
            if not s then
                s = {x = target.Position.X.Offset, y = target.Position.Y.Offset}
                glide[target] = s
            end
            s.sx, s.sy, s.gx, s.gy = start.X.Scale, start.Y.Scale, gx, gy
            if target == root then home = UDim2.new(start.X.Scale, gx, start.Y.Scale, gy) end
        end
    end))
    table.insert(connections, UIS.InputEnded:Connect(function(input)
        if not isPress(input) then return end
        if slide then slide.page.ScrollingEnabled = true end
        drag, slide = nil, nil
    end))
    table.insert(connections, UIS.InputBegan:Connect(function(input, used)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if listening then
            listening(input.KeyCode)
            listening = nil
            return
        end
        if used then return end
        if input.KeyCode == (options.ToggleKey or Enum.KeyCode.RightShift) then window:Toggle() end
        for _, bind in ipairs(keybinds) do
            if bind.Value == input.KeyCode then call(bind.callback, bind.Value) end
        end
    end))

    local current
    local function showTabs()
        for _, tab in ipairs(window.Tabs) do
            local active = tab == current
            tween(tab.button, 0.35, {BackgroundTransparency = active and 0 or 1})
            tab.tint(active and WHITE or theme.icon)
        end
    end
    table.insert(refreshers, showTabs)

    local function select(tab)
        local from = table.find(window.Tabs, current) or 0
        local side = (table.find(window.Tabs, tab) or 1) >= from and 1 or -1
        current = tab
        for _, other in ipairs(window.Tabs) do other.page.Visible = other == tab end
        showTabs()
        chipText.Text = tab.name
        if chipIcon then chipIcon:Destroy() end
        local tint
        chipIcon, tint = picture(tab.icon, 20, chip, {LayoutOrder = 1})
        tint(WHITE)
        tab.page.Position = UDim2.fromOffset(10 + 60 * side, 52)
        tween(tab.page, 0.45, {Position = UDim2.fromOffset(10, 52)})
        if window.Search then window.Search.Text = "" end
        local index = 0
        for _, child in ipairs(tab.page:GetChildren()) do
            if child:IsA("GuiObject") then
                child.Visible = true
                index += 1
                if index <= 10 then
                    local zoomer = child:FindFirstChildOfClass("UIScale") or make("UIScale", {}, child)
                    zoomer.Scale = 0.9
                    task.delay(index * 0.035, tween, zoomer, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
                end
            end
        end
    end

    function window:CreateTab(name, iconName)
        local tab = {name = tostring(name or "Tab"), icon = iconName or "star"}
        tab.button = box("TextButton", "accent", 22, {Text = "", AutoButtonColor = false,
            LayoutOrder = #window.Tabs + 1,
            BackgroundTransparency = 1, Size = UDim2.fromOffset(44, 44)}, dock)
        local art, tint = picture(tab.icon, 26, tab.button)
        tab.tint = tint
        tint(theme.icon)
        function tab:SetIcon(source)
            art:Destroy()
            tab.icon = source or "star"
            art, tab.tint = picture(tab.icon, 26, tab.button)
            tab.tint(current == tab and WHITE or theme.icon)
            if current == tab then select(tab) end
        end
        tab.page = make("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
            Position = UDim2.fromOffset(10, 52), Size = pageSize(), ScrollBarThickness = 3,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y}, panel)
        make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, tab.page)
        make("UIPadding", {PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 10)}, tab.page)

        local function flag(o, element, kind)
            if o.Flag then local value = element.Value
                flags[o.Flag] = {element = element, kind = kind,
                    default = type(value) == "table" and table.clone(value) or value}
            end
            return element
        end
        local order = 0
        local function nextOrder()
            order += 1
            return order
        end
        local function row(class, height)
            local props = {Size = UDim2.new(1, 0, 0, height), LayoutOrder = nextOrder(), ClipsDescendants = true}
            if class == "TextButton" then props.Text, props.AutoButtonColor = "", false end
            local object = box(class, "item", 14, props, tab.page)
            local line = frameLine(object, 1, 0.45)
            local zoomer = make("UIScale", {}, object)
            object.MouseEnter:Connect(function() tween(line, 0.15, {Transparency = 0}) end)
            object.MouseLeave:Connect(function() tween(line, 0.3, {Transparency = 0.45}) end)
            if class == "TextButton" then
                object.MouseButton1Down:Connect(function(x, y)
                    zoomer.Scale = 0.97
                    tween(zoomer, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
                    local wave = make("Frame", {BackgroundColor3 = WHITE, BackgroundTransparency = 0.8,
                        BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
                        Position = UDim2.fromOffset((x - object.AbsolutePosition.X) / scale.Scale, 21)}, object)
                    make("UICorner", {CornerRadius = UDim.new(1, 0)}, wave)
                    tween(wave, 0.5, {Size = UDim2.fromOffset(420, 420), BackgroundTransparency = 1})
                    task.delay(0.5, function() wave:Destroy() end)
                end)
            end
            tab.lastRow = object
            return object
        end
        local function caption(object, text, height, reserve, image)
            local left = 14
            if image then
                local _, tint = picture(image, 24, object, {Position = UDim2.fromOffset(24, (height or 42) / 2)})
                tint(theme.icon)
                table.insert(refreshers, function() tint(theme.icon) end)
                left = 44
            end
            return label(text, 14, "text", object, {Position = UDim2.fromOffset(left, 0),
                Size = UDim2.new(1, -(reserve or 90) - left + 14, 0, height or 42),
                TextTruncate = Enum.TextTruncate.AtEnd})
        end
        local function header(object)
            return make("TextButton", {Text = "", BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 42)}, object)
        end
        local function hold(area, move)
            area.InputBegan:Connect(function(input)
                if not isPress(input) then return end
                drag = nil
                tab.page.ScrollingEnabled = false
                slide = {input = input, move = move, page = tab.page}
                move(input.Position)
            end)
        end
        local function bar(parent, y)
            local hit = make("TextButton", {Text = "", BackgroundTransparency = 1,
                Position = UDim2.fromOffset(14, y), Size = UDim2.new(1, -28, 0, 24)}, parent)
            local track = box("Frame", "bg", 4, {Position = UDim2.new(0, 0, 0.5, -4),
                Size = UDim2.new(1, 0, 0, 8)}, hit)
            return hit, track
        end
        local function partOf(track, position)
            return math.clamp((position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        end

        function tab:CreateImage(o)
            local height = o.Height or 120
            local object = row("Frame", height + 12)
            local frame = picture(o.Image, height, object)
            if not ICONS[o.Image] then frame.Size = UDim2.new(1, -12, 0, height) end
            return {Set = function(_, source)
                frame:Destroy()
                frame = picture(source, height, object)
                if not ICONS[source] then frame.Size = UDim2.new(1, -12, 0, height) end
            end}
        end
        function tab:CreateSection(text)
            return label(text, 12, "muted", tab.page,
                {Size = UDim2.new(1, 0, 0, 20), Font = Enum.Font.GothamBold, LayoutOrder = nextOrder()})
        end
        function tab:CreateDivider()
            local line = box("Frame", "line", 1, {Size = UDim2.new(1, 0, 0, 2),
                LayoutOrder = nextOrder(), BackgroundTransparency = 0.4}, tab.page)
            return line
        end
        function tab:CreateLabel(text)
            local object = row("Frame", 38)
            local textLabel = caption(object, text, 38, 28)
            return {Set = function(_, value) textLabel.Text = tostring(value) end}
        end
        function tab:CreateParagraph(o)
            local object = row("Frame", 0)
            object.AutomaticSize = Enum.AutomaticSize.Y
            make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, object)
            make("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)}, object)
            local heading = label(o.Title or o.Name, 14, "text", object, {Size = UDim2.new(1, 0, 0, 18),
                Font = Enum.Font.GothamBold, LayoutOrder = 1})
            local body = label(o.Content, 13, "muted", object, {Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2})
            return {Set = function(_, title, content)
                heading.Text, body.Text = tostring(title), tostring(content)
            end}
        end
        function tab:CreateButton(o)
            local object = row("TextButton", 42)
            caption(object, o.Name, 42, nil, o.Icon)
            label("›", 22, "muted", object, {Position = UDim2.new(1, -28, 0, 0), Size = UDim2.fromOffset(18, 40)})
            object.Activated:Connect(function()
                object.BackgroundColor3 = theme.accent
                tween(object, 0.35, {BackgroundColor3 = theme.item})
                call(o.Callback)
            end)
        end
        function tab:CreateToggle(o)
            local element = {Value = o.CurrentValue == true}
            local object = row("TextButton", 42)
            caption(object, o.Name, 42, nil, o.Icon)
            local track = make("Frame", {BorderSizePixel = 0, Position = UDim2.new(1, -58, 0.5, -11),
                Size = UDim2.fromOffset(44, 22)}, object)
            make("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
            local knob = make("Frame", {BorderSizePixel = 0, BackgroundColor3 = WHITE,
                Size = UDim2.fromOffset(16, 16)}, track)
            make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
            local function show()
                tween(track, 0.3, {BackgroundColor3 = element.Value and theme.accent or theme.bg})
                tween(knob, 0.3, {Position = UDim2.fromOffset(element.Value and 25 or 3, 3)}, Enum.EasingStyle.Back)
            end
            table.insert(refreshers, show)
            show()
            function element:Set(value)
                element.Value = value == true
                show()
                call(o.Callback, element.Value)
            end
            object.Activated:Connect(function() element:Set(not element.Value) end)
            return flag(o, element, "value")
        end
        function tab:CreateSlider(o)
            local low = o.Range and o.Range[1] or o.Min or 0
            local high = o.Range and o.Range[2] or o.Max or 100
            local element = {Value = math.clamp(o.CurrentValue or low, low, high)}
            local object = row("Frame", 60)
            caption(object, o.Name, 32)
            local number = label("", 13, "muted", object, {Position = UDim2.new(1, -114, 0, 0),
                Size = UDim2.fromOffset(100, 32), TextXAlignment = Enum.TextXAlignment.Right})
            local hit, track = bar(object, 30)
            local fill = box("Frame", "accent", 4, {Size = UDim2.fromScale(0, 1)}, track)
            local function show()
                number.Text = tostring(element.Value) .. (o.Suffix and " " .. o.Suffix or "")
                tween(fill, 0.18, {Size = UDim2.fromScale((element.Value - low) / math.max(high - low, 1e-6), 1)})
            end
            function element:Set(value)
                local step = o.Increment or 1
                value = math.clamp(low + math.floor((value - low) / step + 0.5) * step, low, high)
                value = math.floor(value * 10000 + 0.5) / 10000
                if value == element.Value then return end
                element.Value = value
                show()
                call(o.Callback, value)
            end
            hold(hit, function(position) element:Set(low + (high - low) * partOf(track, position)) end)
            show()
            return flag(o, element, "value")
        end
        function tab:CreateDropdown(o)
            local list = o.Options or {}
            local multi = o.MultipleOptions == true
            local start = o.CurrentOption
            if multi then
                start = type(start) == "table" and table.clone(start) or {start}
            else
                start = start or list[1]
            end
            local element = {Value = start}
            local object = row("Frame", 42)
            local head = header(object)
            caption(object, o.Name, 42, 190)
            local chosen = label("", 13, "muted", object, {Position = UDim2.new(1, -174, 0, 0),
                Size = UDim2.fromOffset(160, 42), TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd})
            local items = make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 42),
                Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y}, object)
            make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, items)
            local expanded = false
            local function resize()
                local shown = element.Value
                if multi then shown = #shown > 0 and table.concat(shown, ", ") or nil end
                chosen.Text = tostring(shown or "—") .. (expanded and "  ▲" or "  ▼")
                tween(object, 0.4, {Size = UDim2.new(1, 0, 0, expanded and 46 + #list * 34 or 42)})
            end
            function element:Set(value)
                element.Value = value
                resize()
                call(o.Callback, value)
            end
            function element:SetOptions(new)
                list = new or {}
                for _, child in ipairs(items:GetChildren()) do
                    if child:IsA("TextButton") then child:Destroy() end
                end
                for index, value in ipairs(list) do
                    local choice = box("TextButton", "bg", 9, {Size = UDim2.new(1, 0, 0, 30),
                        LayoutOrder = index, Text = tostring(value), TextSize = 13,
                        Font = Enum.Font.GothamMedium, AutoButtonColor = false}, items)
                    paint(choice, "TextColor3", "text")
                    choice.Activated:Connect(function()
                        if multi then
                            local picked = table.clone(element.Value)
                            local at = table.find(picked, value)
                            if at then table.remove(picked, at) else table.insert(picked, value) end
                            element:Set(picked)
                        else
                            expanded = false
                            element:Set(value)
                        end
                    end)
                end
                resize()
            end
            head.Activated:Connect(function()
                expanded = not expanded
                resize()
            end)
            element:SetOptions(list)
            return flag(o, element, "value")
        end
        function tab:CreateInput(o)
            local element = {Value = o.CurrentValue or ""}
            local object = row("Frame", 42)
            caption(object, o.Name, 42, 210)
            local field = box("TextBox", "bg", 9, {Position = UDim2.new(1, -188, 0.5, -15),
                Size = UDim2.fromOffset(176, 30), Text = element.Value, ClearTextOnFocus = false,
                PlaceholderText = o.Placeholder or "...", TextSize = 13, Font = Enum.Font.Gotham,
                ClipsDescendants = true}, object)
            paint(field, "TextColor3", "text")
            paint(field, "PlaceholderColor3", "muted")
            function element:Set(value)
                element.Value = tostring(value)
                field.Text = element.Value
                call(o.Callback, element.Value)
            end
            field.FocusLost:Connect(function() element:Set(field.Text) end)
            return flag(o, element, "value")
        end
        function tab:CreateKeybind(o)
            local element = {Value = o.CurrentKeybind or Enum.KeyCode.F, callback = o.Callback}
            local object = row("TextButton", 42)
            caption(object, o.Name, 42, 130)
            local key = label(element.Value.Name, 13, "muted", object, {Position = UDim2.new(1, -114, 0, 0),
                Size = UDim2.fromOffset(100, 42), TextXAlignment = Enum.TextXAlignment.Right})
            function element:Set(value)
                element.Value = value
                key.Text = value.Name
            end
            object.Activated:Connect(function()
                key.Text = "..."
                listening = function(code) element:Set(code) end
            end)
            table.insert(keybinds, element)
            return flag(o, element, "key")
        end
        function tab:CreateColorPicker(o)
            local element = {Value = o.Color or WHITE, Alpha = o.Alpha or 1}
            local h, s, v = element.Value:ToHSV()
            local object = row("Frame", 42)
            local head = header(object)
            caption(object, o.Name)
            local swatch = make("Frame", {BorderSizePixel = 0, Position = UDim2.new(1, -58, 0, 11),
                Size = UDim2.fromOffset(44, 20)}, object)
            make("UICorner", {CornerRadius = UDim.new(0, 7)}, swatch)
            local parts, expanded = {}, false
            local function show()
                element.Value = Color3.fromHSV(h, s, v)
                swatch.BackgroundColor3 = element.Value
                swatch.BackgroundTransparency = 1 - element.Alpha
                tween(parts[1].knob, 0.14, {Position = UDim2.fromScale(h, 0.5)})
                tween(parts[2].knob, 0.14, {Position = UDim2.fromScale(s, 0.5)})
                tween(parts[3].knob, 0.14, {Position = UDim2.fromScale(v, 0.5)})
                tween(parts[4].knob, 0.14, {Position = UDim2.fromScale(element.Alpha, 0.5)})
                parts[2].gradient.Color = ColorSequence.new(WHITE, Color3.fromHSV(h, 1, 1))
                parts[3].gradient.Color = ColorSequence.new(BLACK, Color3.fromHSV(h, s, 1))
                parts[4].gradient.Color = ColorSequence.new(BLACK, element.Value)
            end
            local function colorBar(index, name, apply)
                local y = 42 + (index - 1) * 28
                label(name, 11, "muted", object, {Position = UDim2.fromOffset(14, y), Size = UDim2.fromOffset(60, 24)})
                local hit, track = bar(object, y)
                hit.Position, hit.Size = UDim2.fromOffset(84, y), UDim2.new(1, -98, 0, 24)
                track.BackgroundColor3 = WHITE
                -- полоска цвета не должна перекрашиваться темой
                for i = #painted, 1, -1 do
                    if painted[i][1] == track then table.remove(painted, i) end
                end
                local gradient = make("UIGradient", {}, track)
                local knob = make("Frame", {BorderSizePixel = 0, BackgroundColor3 = WHITE,
                    AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 16)}, track)
                make("UICorner", {CornerRadius = UDim.new(0, 4)}, knob)
                make("UIStroke", {Color = BLACK, Thickness = 1.5}, knob)
                parts[index] = {knob = knob, gradient = gradient}
                hold(hit, function(position)
                    apply(partOf(track, position))
                    show()
                    call(o.Callback, element.Value, element.Alpha)
                end)
            end
            colorBar(1, "Цвет", function(x) h = x end)
            colorBar(2, "Насыщ.", function(x) s = x end)
            colorBar(3, "Яркость", function(x) v = x end)
            colorBar(4, "Альфа", function(x) element.Alpha = x end)
            local rainbow = {}
            for i = 0, 6 do table.insert(rainbow, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
            parts[1].gradient.Color = ColorSequence.new(rainbow)
            function element:Set(color, alpha)
                h, s, v = color:ToHSV()
                element.Alpha = alpha or element.Alpha
                show()
                call(o.Callback, element.Value, element.Alpha)
            end
            head.Activated:Connect(function()
                expanded = not expanded
                tween(object, 0.4, {Size = UDim2.new(1, 0, 0, expanded and 158 or 42)})
            end)
            show()
            return flag(o, element, "color")
        end

        local function small(parent, text, position, size, key)
            local button = box("TextButton", key or "bg", 9, {Position = position, Size = size, Text = text,
                TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false}, parent)
            paint(button, "TextColor3", "text")
            return button
        end

        -- точное число кнопками минус и плюс
        function tab:CreateStepper(o)
            local low, high, step = o.Min or 0, o.Max or 100, o.Increment or 1
            local element = {Value = math.clamp(o.CurrentValue or low, low, high)}
            local object = row("Frame", 42)
            caption(object, o.Name, 42, 160)
            local minus = small(object, "-", UDim2.new(1, -130, 0.5, -14), UDim2.fromOffset(32, 28))
            local number = label("", 13, "text", object, {Position = UDim2.new(1, -94, 0, 0),
                Size = UDim2.fromOffset(48, 42), TextXAlignment = Enum.TextXAlignment.Center})
            local plus = small(object, "+", UDim2.new(1, -42, 0.5, -14), UDim2.fromOffset(32, 28))
            local function show() number.Text = tostring(element.Value) end
            function element:Set(value)
                element.Value = math.clamp(value, low, high)
                show()
                call(o.Callback, element.Value)
            end
            minus.Activated:Connect(function() element:Set(element.Value - step) end)
            plus.Activated:Connect(function() element:Set(element.Value + step) end)
            show()
            return flag(o, element, "value")
        end

        -- выбор одного из нескольких вариантов в одну строку
        function tab:CreateSegment(o)
            local list = o.Options or {}
            local element = {Value = o.CurrentOption or list[1]}
            local object = row("Frame", 72)
            caption(object, o.Name, 32)
            local buttons = {}
            local function show()
                for value, button in pairs(buttons) do
                    tween(button, 0.2, {BackgroundColor3 = value == element.Value and theme.accent or theme.bg})
                end
            end
            function element:Set(value)
                element.Value = value
                show()
                call(o.Callback, value)
            end
            for index, value in ipairs(list) do
                local button = small(object, tostring(value), UDim2.new((index - 1) / #list, 10, 0, 34),
                    UDim2.new(1 / #list, -14, 0, 30))
                buttons[value] = button
                button.Activated:Connect(function() element:Set(value) end)
            end
            table.insert(refreshers, show)
            show()
            return flag(o, element, "value")
        end

        function tab:CreateProgress(o)
            local element = {Value = 0}
            local object = row("Frame", 52)
            caption(object, o.Name, 32)
            local percent = label("0%", 13, "muted", object, {Position = UDim2.new(1, -74, 0, 0),
                Size = UDim2.fromOffset(60, 32), TextXAlignment = Enum.TextXAlignment.Right})
            local track = box("Frame", "bg", 4, {Position = UDim2.fromOffset(14, 34),
                Size = UDim2.new(1, -28, 0, 8)}, object)
            local fill = box("Frame", "accent", 4, {Size = UDim2.fromScale(0, 1)}, track)
            function element:Set(value)
                element.Value = math.clamp(value, 0, 100)
                percent.Text = math.floor(element.Value) .. "%"
                tween(fill, 0.35, {Size = UDim2.fromScale(element.Value / 100, 1)})
            end
            element:Set(o.CurrentValue or 0)
            return element
        end

        -- живой график: Push(число) или Source, который опрашивается сам
        function tab:CreateGraph(o)
            local element, values, bars = {Value = 0}, {}, {}
            local object = row("Frame", 96)
            caption(object, o.Name, 30)
            local now = label("", 13, "muted", object, {Position = UDim2.new(1, -94, 0, 0),
                Size = UDim2.fromOffset(80, 30), TextXAlignment = Enum.TextXAlignment.Right})
            local area = make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 34),
                Size = UDim2.new(1, -28, 0, 52)}, object)
            for i = 1, 30 do
                bars[i] = box("Frame", "accent", 2, {AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new((i - 1) / 30, 0, 1, 0), Size = UDim2.new(1 / 30, -2, 0, 2)}, area)
            end
            function element:Push(value)
                element.Value = value
                table.insert(values, value)
                if #values > 30 then table.remove(values, 1) end
                local top = 1
                for _, item in ipairs(values) do top = math.max(top, item) end
                for i, bar in ipairs(bars) do
                    local item = values[i - (30 - #values)] or 0
                    bar.Size = UDim2.new(1 / 30, -2, math.clamp(item / top, 0.04, 1), 0)
                end
                now.Text = tostring(math.floor(value * 10 + 0.5) / 10)
            end
            if o.Source then
                task.spawn(function()
                    while object.Parent do
                        local ok, value = pcall(o.Source)
                        if ok and type(value) == "number" then element:Push(value) end
                        task.wait(o.Interval or 1)
                    end
                end)
            end
            return element
        end

        -- опасное действие: срабатывает только после удержания
        function tab:CreateHoldButton(o)
            local object = row("TextButton", 42)
            local fill = box("Frame", "accent", 14, {Size = UDim2.fromScale(0, 1),
                BackgroundTransparency = 0.35}, object)
            caption(object, o.Name)
            local press = 0
            object.InputBegan:Connect(function(input)
                if not isPress(input) then return end
                press += 1
                local mine, seconds = press, o.HoldTime or 1
                tween(fill, seconds, {Size = UDim2.fromScale(1, 1)}, Enum.EasingStyle.Linear)
                task.delay(seconds, function()
                    if mine == press then
                        call(o.Callback)
                        tween(fill, 0.2, {Size = UDim2.fromScale(0, 1)})
                    end
                end)
            end)
            object.InputEnded:Connect(function(input)
                if not isPress(input) then return end
                press += 1
                tween(fill, 0.2, {Size = UDim2.fromScale(0, 1)})
            end)
            return {}
        end

        function tab:CreateChecklist(o)
            local list = o.Options or {}
            local element = {Value = table.clone(o.CurrentValue or {})}
            local object = row("Frame", 38 + #list * 32)
            caption(object, o.Name, 34)
            local marks = {}
            local function show()
                for value, mark in pairs(marks) do
                    local on = table.find(element.Value, value) ~= nil
                    mark.Text = (on and "[x]  " or "[ ]  ") .. tostring(value)
                    tween(mark, 0.2, {BackgroundColor3 = on and theme.accent or theme.bg})
                end
            end
            function element:Set(value)
                element.Value = table.clone(value)
                show()
                call(o.Callback, element.Value)
            end
            for index, value in ipairs(list) do
                local mark = small(object, "", UDim2.fromOffset(10, 2 + index * 32), UDim2.new(1, -20, 0, 28))
                marks[value] = mark
                mark.Activated:Connect(function()
                    local picked = table.clone(element.Value)
                    local at = table.find(picked, value)
                    if at then table.remove(picked, at) else table.insert(picked, value) end
                    element:Set(picked)
                end)
            end
            table.insert(refreshers, show)
            show()
            return flag(o, element, "value")
        end

        function tab:CreateCopyBox(o)
            local element = {Value = tostring(o.Text or "")}
            local object = row("Frame", 42)
            local text = caption(object, o.Name or element.Value, 42, 110)
            local button = small(object, "Copy", UDim2.new(1, -82, 0.5, -14), UDim2.fromOffset(70, 28), "accent")
            function element:Set(value)
                element.Value = tostring(value)
                if not o.Name then text.Text = element.Value end
            end
            button.Activated:Connect(function()
                local ok = setclipboard and pcall(setclipboard, element.Value)
                button.Text = ok and "Done" or "No access"
                task.delay(1.5, function() button.Text = "Copy" end)
            end)
            return element
        end

        function tab:CreatePlayerCard(o)
            local element = {}
            local object = row("Frame", 64)
            local photo = box("ImageLabel", "bg", 24, {Position = UDim2.fromOffset(10, 8),
                Size = UDim2.fromOffset(48, 48)}, object)
            local name = label("", 15, "text", object, {Position = UDim2.fromOffset(70, 10),
                Size = UDim2.new(1, -80, 0, 22), Font = Enum.Font.GothamBold})
            local info = label("", 12, "muted", object, {Position = UDim2.fromOffset(70, 32),
                Size = UDim2.new(1, -80, 0, 20)})
            function element:Set(player)
                player = player or Players.LocalPlayer
                element.Value = player
                photo.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
                name.Text = player.DisplayName
                info.Text = "@" .. player.Name .. "  |  " .. player.AccountAge .. " days"
            end
            element:Set(o and o.Player)
            return element
        end

        function tab:CreateCountdown(o)
            local element = {Value = o.Seconds or 60}
            local object = row("Frame", 42)
            caption(object, o.Name, 42, 170)
            local time = label("", 14, "text", object, {Position = UDim2.new(1, -160, 0, 0),
                Size = UDim2.fromOffset(70, 42), Font = Enum.Font.GothamBold})
            local button = small(object, "Start", UDim2.new(1, -82, 0.5, -14), UDim2.fromOffset(70, 28), "accent")
            local run = 0
            local function show() time.Text = string.format("%02d:%02d", element.Value // 60, element.Value % 60) end
            function element:Stop()
                run += 1
                element.Value, button.Text = o.Seconds or 60, "Start"
                show()
            end
            function element:Start()
                run += 1
                local mine = run
                button.Text = "Stop"
                task.spawn(function()
                    while mine == run and element.Value > 0 and object.Parent do
                        task.wait(1)
                        if mine == run then
                            element.Value -= 1
                            show()
                        end
                    end
                    if mine == run and object.Parent then
                        element:Stop()
                        call(o.Callback)
                    end
                end)
            end
            button.Activated:Connect(function()
                if button.Text == "Start" then element:Start() else element:Stop() end
            end)
            show()
            return element
        end

        for _, kind in ipairs({"Stepper", "Segment", "Progress", "Graph", "HoldButton", "Checklist",
            "CopyBox", "PlayerCard", "Countdown", "Button", "Toggle", "Slider", "Dropdown", "Input", "Keybind",
            "ColorPicker", "Label", "Paragraph", "Image"}) do
            local create = tab["Create" .. kind]
            if create then
                tab["Create" .. kind] = function(self, o)
                    tab.lastRow = nil
                    local element = create(self, o) or {}
                    local object, lock = tab.lastRow, nil
                    if type(element) ~= "table" or not object then return element end
                    element.Row = object
                    function element:SetVisible(value) object.Visible = value == true end
                    function element:Destroy() object:Destroy() end
                    if kind ~= "Paragraph" then
                        function element:Lock(reason)
                            if lock then return end
                            lock = box("TextButton", "bg", 14, {Size = UDim2.fromScale(1, 1), ZIndex = 10,
                                Text = reason or "Locked", TextSize = 13, Font = Enum.Font.GothamBold,
                                BackgroundTransparency = 0.15, AutoButtonColor = false}, object)
                            paint(lock, "TextColor3", "muted")
                        end
                        function element:Unlock()
                            if lock then lock:Destroy() lock = nil end
                        end
                    end
                    if kind == "Button" then
                        function element:Set(text)
                            local caption = object:FindFirstChildOfClass("TextLabel")
                            if caption then caption.Text = tostring(text) end
                        end
                    end
                    if kind == "Dropdown" then element.Refresh = element.SetOptions end
                    return element
                end
            end
        end

        table.insert(window.Tabs, tab)
        dock.Size = UDim2.fromOffset(math.min(#window.Tabs * 52 + 2, WIDTH - 140), 54)
        tab.button.Activated:Connect(function() select(tab) end)
        if not current then select(tab) else showTabs() end
        return tab
    end

    window.Flags = flags
    local search = box("TextBox", "item", 10, {Position = UDim2.new(0.5, -75, 0, 13),
        Size = UDim2.fromOffset(130, 28), Text = "", PlaceholderText = "Search...", TextSize = 13,
        Font = Enum.Font.Gotham, ClearTextOnFocus = false, ClipsDescendants = true}, panel)
    paint(search, "TextColor3", "text")
    paint(search, "PlaceholderColor3", "muted")
    window.Search = search
    search:GetPropertyChangedSignal("Text"):Connect(function()
        if not current then return end
        local query = string.lower(search.Text)
        for _, child in ipairs(current.page:GetChildren()) do
            if child:IsA("GuiObject") then
                local found = query == ""
                local parts = child:GetDescendants()
                table.insert(parts, child)
                for _, part in ipairs(parts) do
                    if not found and (part:IsA("TextLabel") or part:IsA("TextButton")) then
                        found = string.find(string.lower(part.Text), query, 1, true) ~= nil
                    end
                end
                child.Visible = found
            end
        end
    end)

    function window:IsVisible() return open end
    function window:SetVisibility(value)
        if (value == true) ~= open then window:Toggle() end
    end

    function window:Dialog(o)
        local cover = box("TextButton", "bg", 18, {Text = "", AutoButtonColor = false, ZIndex = 20,
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, panel)
        tween(cover, 0.2, {BackgroundTransparency = 0.25})
        local card = box("Frame", "panel", 16, {AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 21,
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 150)}, cover)
        frameLine(card, 2, 0)
        local zoomer = make("UIScale", {Scale = 0.7}, card)
        tween(zoomer, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
        label(o.Title, 16, "text", card, {Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 24),
            Font = Enum.Font.GothamBold})
        label(o.Content, 13, "muted", card, {Position = UDim2.fromOffset(16, 40), Size = UDim2.new(1, -32, 0, 50),
            TextWrapped = true})
        for index, choice in ipairs({{o.Confirm or "OK", "accent", o.Callback},
            {o.Cancel or "Cancel", "item", o.OnCancel}}) do
            local button = box("TextButton", choice[2], 10, {Text = choice[1], TextSize = 14,
                Font = Enum.Font.GothamBold, AutoButtonColor = false, Size = UDim2.fromOffset(128, 36),
                Position = UDim2.fromOffset(index == 1 and 16 or 156, 100)}, card)
            paint(button, "TextColor3", "text")
            button.Activated:Connect(function()
                cover:Destroy()
                call(choice[3])
            end)
        end
    end

    function window:AddAction(name, callback)
        local button = box("TextButton", "panel", 14, {Size = UDim2.fromOffset(0, 32), Text = tostring(name),
            AutomaticSize = Enum.AutomaticSize.X, TextSize = 13, Font = Enum.Font.GothamMedium,
            AutoButtonColor = false, LayoutOrder = #actions:GetChildren()}, actions)
        paint(button, "TextColor3", "text")
        frameLine(button)
        make("UIPadding", {PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16)}, button)
        button.Activated:Connect(function()
            button.BackgroundColor3 = theme.accent
            tween(button, 0.35, {BackgroundColor3 = theme.panel})
            call(callback)
        end)
        actions.Visible = true
        for _, tab in ipairs(window.Tabs) do tab.page.Size = pageSize() end
    end

    function window:SetTheme(name)
        theme = THEMES[name] or theme
        for i = #painted, 1, -1 do
            local item = painted[i]
            local object = item[1]
            if not object:IsDescendantOf(gui) then
                table.remove(painted, i)
            elseif item.radius then
                object[item[2]] = corners(item.radius)
            elseif item.thick then
                object[item[2]] = thick(item.thick)
            else
                object[item[2]] = theme[item[3]]
            end
        end
        for _, refresh in ipairs(refreshers) do refresh() end
    end

    local notes = make("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 270, 1, -32)}, gui)
    make("UIListLayout", {Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom,
        SortOrder = Enum.SortOrder.LayoutOrder}, notes)
    function window:Notify(o)
        local slot = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 62)}, notes)
        local note = box("Frame", "panel", 14, {Position = UDim2.fromOffset(300, 0),
            Size = UDim2.fromScale(1, 1)}, slot)
        frameLine(note)
        if o.Image or logoSource then
            picture(o.Image or logoSource, 36, note).Position = UDim2.new(0, 28, 0.5, 0)
        else
            logo(36, note).Position = UDim2.new(0, 28, 0.5, 0)
        end
        label(o.Title or "Boll UI", 14, "text", note, {Position = UDim2.fromOffset(52, 6),
            Size = UDim2.new(1, -62, 0, 20), Font = Enum.Font.GothamBold})
        label(o.Content, 12, "muted", note, {Position = UDim2.fromOffset(52, 28),
            Size = UDim2.new(1, -62, 0, 28), TextWrapped = true})
        local timer = box("Frame", "accent", 2, {Position = UDim2.new(0, 14, 1, -5),
            Size = UDim2.new(1, -28, 0, 3)}, note)
        tween(timer, o.Duration or 4, {Size = UDim2.fromOffset(0, 3)}, Enum.EasingStyle.Linear)
        tween(note, 0.45, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back)
        task.delay(o.Duration or 4, function()
            tween(note, 0.3, {Position = UDim2.fromOffset(300, 0)})
            task.delay(0.35, function() slot:Destroy() end)
        end)
    end

    -- сохранение настроек: элементам нужен Flag
    function window:SaveConfig()
        if not writefile then return false end
        local data = {}
        for name, item in pairs(flags) do
            local element = item.element
            if item.kind == "color" then
                local c = element.Value
                data[name] = {c.R, c.G, c.B, element.Alpha}
            elseif item.kind == "key" then
                data[name] = element.Value.Name
            else
                data[name] = element.Value
            end
        end
        return (pcall(function() writefile(folder .. ".json", HttpService:JSONEncode(data)) end))
    end
    function window:LoadConfig()
        if not (readfile and isfile and isfile(folder .. ".json")) then return false end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(folder .. ".json")) end)
        if not ok then return false end
        for name, value in pairs(data) do
            local item = flags[name]
            if item then
                pcall(function()
                    if item.kind == "color" then
                        item.element:Set(Color3.new(value[1], value[2], value[3]), value[4])
                    elseif item.kind == "key" then
                        item.element:Set(Enum.KeyCode[value])
                    else
                        item.element:Set(value)
                    end
                end)
            end
        end
        return true
    end

    -- виджеты: маленькие плавающие кнопки, переключатели и плашки поверх игры
    function window:CreateWidget(o)
        o = o or {}
        local widget = {Value = o.CurrentValue == true}
        local index = #widgets
        local object = box("TextButton", "panel", 16, {Text = "", AutoButtonColor = false,
            Position = o.Position or UDim2.new(1, -180, 0, 110 + index * 54),
            Size = UDim2.fromOffset(o.Width or 160, 46)}, gui)
        frameLine(object, 1.5, 0)
        local art, tint
        local left = 12
        if o.Icon then
            art, tint = picture(o.Icon, 26, object, {Position = UDim2.new(0, 24, 0.5, 0)})
            left = 44
        end
        local text = label(o.Text or o.Name or "Widget", 13, "text", object, {Position = UDim2.fromOffset(left, 0),
            Size = UDim2.new(1, -left - 8, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd})
        local function show()
            object.BackgroundColor3 = widget.Value and theme.accent or theme.panel
            if tint then tint(widget.Value and WHITE or theme.icon) end
        end
        table.insert(refreshers, show)
        show()
        function widget:SetText(value) text.Text = tostring(value) end
        function widget:SetVisible(value) object.Visible = value == true end
        function widget:Set(value)
            widget.Value = value == true
            show()
            call(o.Callback, widget.Value)
        end
        function widget:Destroy() object:Destroy() end
        startDrag(object, object)
        object.Activated:Connect(function()
            if travelled >= 8 then return end
            if o.Type == "Toggle" then
                widget:Set(not widget.Value)
            else
                call(o.Callback)
            end
        end)
        table.insert(widgets, widget)
        return widget
    end

    -- профили, перенос настроек и сброс
    local function snapshot()
        local data = {}
        for name, item in pairs(flags) do
            local element = item.element
            if item.kind == "color" then
                local c = element.Value
                data[name] = {c.R, c.G, c.B, element.Alpha}
            elseif item.kind == "key" then
                data[name] = element.Value.Name
            else
                data[name] = element.Value
            end
        end
        return data
    end
    local function restore(data)
        for name, value in pairs(data) do
            local item = flags[name]
            if item then
                pcall(function()
                    if item.kind == "color" then
                        item.element:Set(Color3.new(value[1], value[2], value[3]), value[4])
                    elseif item.kind == "key" then
                        item.element:Set(Enum.KeyCode[value])
                    else
                        item.element:Set(value)
                    end
                end)
            end
        end
    end
    local function profile(name)
        return folder .. "_" .. string.gsub(tostring(name), "[^%w_%-]", "_") .. ".json"
    end
    function window:SaveProfile(name)
        if not writefile then return false end
        return (pcall(function() writefile(profile(name), HttpService:JSONEncode(snapshot())) end))
    end
    function window:LoadProfile(name)
        if not (readfile and isfile and isfile(profile(name))) then return false end
        return (pcall(function() restore(HttpService:JSONDecode(readfile(profile(name)))) end))
    end
    function window:DeleteProfile(name)
        if not (delfile and isfile and isfile(profile(name))) then return false end
        return (pcall(delfile, profile(name)))
    end
    function window:ExportConfig()
        local text = HttpService:JSONEncode(snapshot())
        if setclipboard then pcall(setclipboard, text) end
        return text
    end
    function window:ImportConfig(text)
        local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
        if not ok or type(data) ~= "table" then return false end
        restore(data)
        return true
    end
    function window:ResetDefaults()
        for _, item in pairs(flags) do
            local value = item.default
            if type(value) == "table" then value = table.clone(value) end
            pcall(function() item.element:Set(value) end)
        end
    end

    window.ModifyTheme = window.SetTheme
    window.SaveConfiguration = window.SaveConfig
    window.LoadConfiguration = window.LoadConfig

    function window:Destroy()
        for _, connection in ipairs(connections) do connection:Disconnect() end
        gui:Destroy()
        env.BollGen4 = nil
    end

    local function reveal()
        loading = false
        root.Visible = true
        scale.Scale = fit * 0.8
        tween(scale, 0.45, {Scale = fit}, Enum.EasingStyle.Back)
    end
    local function start()
        if options.Splash == false then reveal() else splash(gui, "Boll UI", reveal) end
    end

    local keys = options.KeySystem and (options.KeySettings or {})
    local function valid(value)
        local list = type(keys.Key) == "table" and keys.Key or {keys.Key}
        return table.find(list, (string.gsub(tostring(value), "%s", ""))) ~= nil
    end
    local keyFile = folder .. ".key"
    if not keys or (keys.SaveKey and isfile and isfile(keyFile) and valid(readfile(keyFile))) then
        start()
    else
        -- пока нет ключа, само меню не открывается
        local card = box("Frame", "bg", 18, {AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 190), Active = true}, gui)
        frameLine(card, 2, 0)
        mark(44, card, UDim2.new(0, 34, 0, 36))
        label(keys.Title or options.Name or "Boll UI", 16, "text", card, {Position = UDim2.fromOffset(64, 20),
            Size = UDim2.new(1, -74, 0, 32), Font = Enum.Font.GothamBold})
        local field = box("TextBox", "item", 10, {Position = UDim2.fromOffset(16, 68),
            Size = UDim2.new(1, -32, 0, 36), Text = "", PlaceholderText = "Ключ...", TextSize = 14,
            Font = Enum.Font.Gotham, ClearTextOnFocus = false, ClipsDescendants = true}, card)
        paint(field, "TextColor3", "text")
        local note = label(keys.Note or "", 12, "muted", card, {Position = UDim2.fromOffset(16, 108),
            Size = UDim2.new(1, -32, 0, 22), TextWrapped = true})
        local check = box("TextButton", "accent", 10, {Position = UDim2.fromOffset(16, 138),
            Size = UDim2.new(1, -32, 0, 36), Text = "Войти", TextSize = 14, TextColor3 = WHITE,
            Font = Enum.Font.GothamBold, AutoButtonColor = false}, card)
        check.Activated:Connect(function()
            if not valid(field.Text) then
                note.Text = "Неверный ключ"
                return
            end
            if keys.SaveKey and writefile then pcall(writefile, keyFile, (string.gsub(field.Text, "%s", ""))) end
            card:Destroy()
            start()
        end)
    end

    env.BollGen4 = window
    return window
end

---------------------------------------------------------------- автозапуск
-- запустили только ссылку: открывается пробное меню с загрузкой
function Boll:Demo()
    local window = self:CreateWindow({Name = "Boll UI"})
    local home = window:CreateTab("Главная", "home")
    home:CreateSection("ПРОВЕРКА")
    home:CreateButton({Name = "Уведомление", Callback = function()
        window:Notify({Title = "Boll UI", Content = "Всё работает"})
    end})
    home:CreateToggle({Name = "Переключатель"})
    home:CreateSlider({Name = "Слайдер", Range = {0, 100}, CurrentValue = 40})
    home:CreateDropdown({Name = "Список", Options = {"Один", "Два", "Три"}})
    home:CreateColorPicker({Name = "Цвет", Color = rgb(140, 72, 226)})
    home:CreateSegment({Name = "Режим", Options = {"Мягко", "Средне", "Быстро"}})
    local settings = window:CreateTab("Настройки", "gear")
    settings:CreateDropdown({Name = "Тема", Options = {"Midnight", "Crimson", "Terra"},
        Callback = function(name) window:SetTheme(name) end})
    window:CreateTab("Визуал", "eye"):CreateLabel("Пустая вкладка")
    return window
end

task.delay(0.3, function()
    local env = (getgenv and getgenv()) or _G
    if Boll._ignited or env.BollNoDemo then return end
    local ok, err = pcall(function() Boll:Demo() end)
    if not ok then
        warn("[Boll UI] запуск: " .. tostring(err))
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification",
                {Title = "Boll UI: ошибка", Text = tostring(err), Duration = 20})
        end)
    end
end)

return Boll
