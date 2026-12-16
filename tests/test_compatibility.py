import unittest
from bootstrap import ROOT,CORE,load,Lua51,LuaJIT,between
class MicrobarCompatibility(unittest.TestCase):
 def test_native_name_parent_texture_and_glyph_lifecycle(self):
  for engine in [Lua51,LuaJIT]:
   with self.subTest(engine=engine):
    v=load(engine);v.execute('''
     ElvUI_MicroBar=CreateFrame('Frame','ElvUI_MicroBar',UIParent)
     AB.MICRO_BUTTONS={'CharacterMicroButton','UnknownMicroButton'}
     function AB:UpdateMicroButtonTexture(name)lastTexture=name end
     function AB:UpdateMicroButtons()nativeUpdates=(nativeUpdates or 0)+1 end
     function AB:UpdateMicroBarTextures()end
     local W=getmetatable(UIParent).__index
     function W:GetNormalTexture()return self.normal end
     function W:GetPushedTexture()return self.pushed end
     function W:GetDisabledTexture()return self.disabled end
     function W:SetShown(v)if v then self:Show()else self:Hide()end end
     function W:SetTextColor(...)self.textColor={...}end
     for _,name in ipairs(AB.MICRO_BUTTONS)do local b=CreateFrame('Button',name,UIParent);b.normal=b:CreateTexture();b.normal:SetTexture('NORMAL');b.normal:SetAlpha(.7);b.pushed=b:CreateTexture();b.pushed:SetTexture('PUSHED')end
     LibStub=function()return{RegisterPlugin=function()end}end
    ''')
    source=(CORE/'ElvUI/Core/Modules/ActionBars/MicroBar.lua').read_text('utf-8-sig')
    v.execute('local AB,microBar,onEnter,onLeave=_G.AB,ElvUI_MicroBar,function()end,function()end\n'+between(source,'function AB:HandleMicroButton(', '\nfunction AB:UpdateMicroButtonsParent('))
    v.execute((ROOT/'ElvUI_MicrobarEnhancement/ElvUI_MicrobarEnhancement.lua').read_text('utf-8-sig'),'ElvUI_MicrobarEnhancement')
    v.execute('''
     E.db.microbarEnhancement=M.copy(P.microbarEnhancement)
     local b=CharacterMicroButton;AB:HandleMicroButton(b,'CharacterMicroButton')
     local glyph=b.mortoizeMicroGlyph;assert(glyph and b:GetParent()==ElvUI_MicroBar and AB.MICRO_CLASSIC.CharacterMicroButton.normal=='NORMAL')
     AB:HandleMicroButton(UnknownMicroButton,'UnknownMicroButton');assert(not UnknownMicroButton.mortoizeMicroGlyph and lastTexture=='UnknownMicroButton')
     E.db.microbarEnhancement.symbolic=true;AB:UpdateMicroButtons();assert(glyph:IsShown()and b.normal:GetAlpha()==0 and nativeUpdates==1)
     E.db.microbarEnhancement.symbolic=false;AB:UpdateMicroButtons();assert(not glyph:IsShown()and b.normal:GetAlpha()==.7 and b.mortoizeMicroGlyph==glyph)
     AB:UpdateMicroBarTextures();assert(b.mortoizeMicroGlyph==glyph and UnknownMicroButton.normal:GetAlpha()==.7)
    ''')
if __name__=='__main__':unittest.main()
