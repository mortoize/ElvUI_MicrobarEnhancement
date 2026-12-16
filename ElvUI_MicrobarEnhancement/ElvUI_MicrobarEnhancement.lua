local E,L,V,P,G=unpack(ElvUI)
local AB=E:GetModule('ActionBars')
local addon=...
local EP=LibStub('LibElvUIPlugin-1.0')
P.microbarEnhancement={symbolic=false,backdrop=false,backdropSpacing=2,transparentBackdrop=false,classColor=false,colorS={r=1,g=1,b=1}}
local symbols={CharacterMicroButton=L.CHARACTER_SYMBOL,SpellbookMicroButton=L.SPELLBOOK_SYMBOL,TalentMicroButton=L.TALENTS_SYMBOL,
 AchievementMicroButton=L.ACHIEVEMENT_SYMBOL,QuestLogMicroButton=L.QUEST_SYMBOL,SocialsMicroButton=L.SOCIAL_SYMBOL,
 PVPMicroButton=L.PVP_SYMBOL,LFDMicroButton=L.LFD_SYMBOL,MainMenuMicroButton=L.MENU_SYMBOL,HelpMicroButton=L.HELP_SYMBOL}
local function settings()
 local db=E.db.microbarEnhancement
 if not db.migrated then
  local old=E.db.mortoizeCompat and E.db.mortoizeCompat.microbar
  if old then
   for _,key in ipairs({'symbolic','backdrop','backdropSpacing','transparentBackdrop','classColor'})do if old[key]~=nil then db[key]=old[key]end end
   if type(old.colorS)=='table'then db.colorS=E:CopyTable({},old.colorS)end
  end
  db.migrated=true
 end
 return db
end
local function buttonStyle(button,name)
 local symbol=symbols[name or button:GetName()]
 if not symbol then return end
 local db=settings();local glyph=button.mortoizeMicroGlyph
 if not glyph then
  glyph=button:CreateFontString(nil,'OVERLAY');glyph:FontTemplate();glyph:SetPoint('CENTER',button,'CENTER',0,-1)
  button.mortoizeMicroGlyph=glyph;button.mortoizeMicroAlpha={}
 end
 glyph:SetText(symbol);glyph:SetShown(db.symbolic)
 local color=db.classColor and E:ClassColor(E.myclass)or db.colorS
 color=color or db.colorS;glyph:SetTextColor(color.r,color.g,color.b)
 local textures={button:GetNormalTexture(),button:GetPushedTexture(),button.GetDisabledTexture and button:GetDisabledTexture(),button.Portrait}
 for _,texture in pairs(textures)do
  if texture then
   local saved=button.mortoizeMicroAlpha[texture]
   if db.symbolic then
    if saved==nil or texture:GetAlpha()~=0 then button.mortoizeMicroAlpha[texture]=texture:GetAlpha()end
    texture:SetAlpha(0)
   elseif saved~=nil then
    if texture:GetAlpha()==0 then texture:SetAlpha(saved)end
    button.mortoizeMicroAlpha[texture]=nil
   end
  end
 end
end
local function update()
 for _,name in pairs(AB.MICRO_BUTTONS)do local button=_G[name];if button then buttonStyle(button,name)end end
 local bar=_G.ElvUI_MicroBar;if not bar then return end
 if not bar.mortoizeEnhancementBackdrop then
  local frame=CreateFrame('Frame',nil,bar);frame:SetFrameLevel(math.max(0,bar:GetFrameLevel()-1));frame:SetTemplate()
  bar.mortoizeEnhancementBackdrop=frame
 end
 local db=settings();local frame=bar.mortoizeEnhancementBackdrop
 frame:SetTemplate(db.transparentBackdrop and'Transparent'or'Default');frame:SetOutside(bar,db.backdropSpacing,db.backdropSpacing);frame:SetShown(db.backdrop)
end
local function options()
 local args={}
 for i,key in ipairs({'symbolic','backdrop','transparentBackdrop','classColor'})do
  args[key]={type='toggle',order=i,name=key,get=function()return settings()[key]end,set=function(_,value)settings()[key]=value;update()end}
 end
 args.backdropSpacing={type='range',order=5,name=L['Backdrop Spacing'],min=0,max=10,step=1,get=function()return settings().backdropSpacing end,set=function(_,value)settings().backdropSpacing=value;update()end}
 args.color={type='color',order=6,name=COLOR,get=function()local c=settings().colorS;return c.r,c.g,c.b end,set=function(_,r,g,b)local c=settings().colorS;c.r,c.g,c.b=r,g,b;update()end}
 E.Options.args.actionbar.args.microbar.args.microbarEnhanced={type='group',name='Microbar Enhancement',order=10,inline=true,args=args}
end
-- Native methods keep their signatures, texture logic and frame ownership.
hooksecurefunc(AB,'HandleMicroButton',function(_,button,name)buttonStyle(button,name)end)
hooksecurefunc(AB,'UpdateMicroButtons',update)
hooksecurefunc(AB,'UpdateMicroBarTextures',update)
EP:RegisterPlugin(addon,options)
