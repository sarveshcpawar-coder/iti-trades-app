/* Lessons that Electrician and Wireman share. Each page puts them under its own LO number. */
const ELECTRIC=(()=>{
const {box,ul,tb}=ClassPage;
return {
ohm:{t:'ओहमचा नियम, सिरीज व पॅरलल',steps:[
{t:'सिरीज की पॅरलल?',lab:'प्रयोग',who:'sir',say:'पिवळे ठिपके म्हणजे <b>करंट</b>. व्होल्टेज वाढवा, जोडणी बदला, एक बल्ब काढून पाहा.',type:'anim',scene:'bulbs'},
{t:'एका नजरेत',lab:'शिका',who:'priya',say:'वहीत उतरवा. <b>V = I × R</b> कधीच विसरू नका.',type:'html',html:`${tb(['','सिरीज','पॅरलल'],[
['<b>करंट</b>','सगळीकडे सारखा','शाखांमध्ये वाटला जातो'],['<b>व्होल्टेज</b>','वाटले जाते','सगळीकडे सारखे'],['<b>एकूण R</b>','R = R₁ + R₂','1/R = 1/R₁ + 1/R₂ (सर्वात लहानपेक्षाही कमी)'],['<b>एक तुटला तर</b>','सगळे बंद','बाकी चालू'],['<b>कुठे</b>','फ्यूज, स्विच, अ‍ॅमीटर','घराचे वायरिंग, व्होल्टमीटर']])}
<div class="grid2" style="margin-top:.8em">${box('ओहमचा नियम',ul(['तापमान स्थिर असताना करंट व्होल्टेजच्या <b>सम</b> प्रमाणात','करंट रेझिस्टन्सच्या <b>व्यस्त</b> प्रमाणात','I = V ÷ R · V = I × R · R = V ÷ I']))}
${box('उदाहरण',ul(['12 V, दोन 12 Ω बल्ब <b>सिरीज</b>: R = 24 Ω, I = 12 ÷ 24 = <b>0.5 A</b>','तेच <b>पॅरलल</b>: R = 6 Ω, I = 12 ÷ 6 = <b>2 A</b>']),'tip')}</div>`},
{t:'सिरीज की पॅरलल? ओळखा',lab:'खेळ',who:'rahul',say:'प्रत्येक वाक्य <b>कोणत्या जोडणीचे</b> आहे?',type:'tick',labels:['सिरीज','पॅरलल'],items:[['सगळ्या उपकरणांना पूर्ण 240 V मिळते',1],['एक दिवा गेला की सगळी माळ बंद',0],['अ‍ॅमीटर असा जोडतात',0],['व्होल्टमीटर असा जोडतात',1],['फ्यूज असा जोडतात',0],['जास्त उपकरणे लावली की एकूण करंट वाढतो',1],['जास्त बल्ब लावले की प्रकाश मंद होतो',0]]},
{t:'चाचणी',lab:'चाचणी',who:'mistri',say:'<b>5 प्रश्न</b>.',type:'quiz',qs:[
{src:'CBT',q:'Which electrical quantity is inversely proportional to the current as per Ohm’s law?',m:'ओहमच्या नियमानुसार करंटच्या व्यस्त प्रमाणात काय असते?',o:[['Power','पॉवर'],['Voltage','व्होल्टेज'],['Resistance','रेझिस्टन्स'],['Energy','ऊर्जा']],a:2,w:'I = V ÷ R. R वाढला की I कमी.'},
{src:'सराव',q:'What electrical quantities are related in Ohm’s law?',m:'ओहमच्या नियमात कोणत्या राशी येतात?',o:[['Current, resistance and power','करंट, रेझिस्टन्स, पॉवर'],['Current, voltage and resistivity','करंट, व्होल्टेज, रेझिस्टिव्हिटी'],['Current, voltage and resistance','करंट, व्होल्टेज, रेझिस्टन्स'],['Voltage, resistance and current density','व्होल्टेज, रेझिस्टन्स, करंट डेन्सिटी']],a:2,w:'V = I × R.'},
{src:'सराव',q:'Two 12 Ω resistors are connected in parallel. What is the total resistance?',m:'दोन 12 Ω रेझिस्टर पॅरललमध्ये. एकूण रेझिस्टन्स किती?',o:['24 Ω','12 Ω','6 Ω','3 Ω'],a:2,w:'सारखे दोन असतील तर अर्धा: 12 ÷ 2 = 6 Ω.'},
{src:'सराव',q:'How is an ammeter connected in a circuit?',m:'अ‍ॅमीटर कसा जोडतात?',o:[['In series with the load','लोडच्या सिरीजमध्ये'],['In parallel with the load','लोडच्या पॅरललमध्ये'],['Across the supply','सप्लायला थेट'],['To earth','अर्थला']],a:0,w:'सगळा करंट त्यातून जायला हवा. पॅरलल लावला तर जळतो.'},
{src:'सराव',q:'What happens to the other lamps if one lamp in a series circuit fuses?',m:'सिरीजमधला एक बल्ब उडाला तर?',o:[['They glow brighter','जास्त चमकतात'],['They all go off','सगळे बंद होतात'],['They glow dim','मंद होतात'],['No change','काही बदल नाही']],a:1,w:'रस्ता एकच असतो, तो तुटतो.'}]}],
end:'<b>V = I × R.</b> सिरीज: करंट सारखा, व्होल्टेज वाटले. पॅरलल: व्होल्टेज सारखे, करंट वाटला.<br>घराचे वायरिंग नेहमी <b>पॅरलल</b>.'},

wiring:{t:'जिन्याचे वायरिंग व MCB',steps:[
{t:'जिन्याचा दिवा (Staircase wiring)',lab:'करून पाहा',who:'rahul',say:'खाली स्विच दाबून वर गेलो, आता वरून दिवा <b>बंद कसा करायचा</b>? दोन्ही स्विच दाबून पाहा.',type:'anim',scene:'stair'},
{t:'MCB च्या आत काय होते?',lab:'आत पाहा',who:'sir',say:'<b>ओव्हरलोड</b> आणि <b>शॉर्ट सर्किट</b> यांत MCB वेगळ्या पद्धतीने ट्रिप होतो. दोन्ही करून पाहा.',type:'anim',scene:'mcb'},
{t:'एका नजरेत',lab:'शिका',who:'priya',say:'कोणते उपकरण <b>कशापासून</b> वाचवते, ते नीट लक्षात ठेवा.',type:'html',html:`${tb(['उपकरण','कशापासून संरक्षण','कसे'],[
['<b>Fuse</b>','शॉर्ट सर्किट, ओव्हरलोड','तार वितळते, नवीन घालावी लागते'],['<b>MCB</b>','शॉर्ट सर्किट, ओव्हरलोड','सोलेनॉइड व बायमेटल, परत ON करता येतो'],['<b>MCCB</b>','तेच, जास्त करंटसाठी','सेटिंग बदलता येते'],['<b>RCCB / ELCB</b>','गळती, विजेचा धक्का','जाणारा व येणारा करंट यातील फरक']])}
<div class="grid2" style="margin-top:.8em">${box('किती स्विच लागतात?',tb(['ठिकाणे','टू-वे','इंटरमीडिएट'],[['2','2','0'],['3','2','1'],['4','2','2']]))}
${box('MCB सीरीज',ul(['<b>L सीरीज</b>: गीझर, ओव्हन, साधे दिवे','<b>G सीरीज</b>: मोटर, AC, हॅलोजन (सुरुवातीला जास्त करंट)','<b>DC सीरीज</b>: DC सर्किट, लोकोमोटिव्ह']),'tip')}</div>`},
{t:'सुरक्षित की धोकादायक?',lab:'सुरक्षा',who:'mistri',say:'प्रत्येक गोष्ट <b>बरोबर की चूक</b> ते सांगा.',type:'tick',labels:['सुरक्षित','धोकादायक'],items:[['कामाआधी मेन स्विच बंद करून टेस्टरने तपासणे',0],['स्विच न्यूट्रलवर लावणे',1,'स्विच बंद असूनही होल्डरमध्ये फेज राहते'],['ट्रिप झालेला MCB कारण न शोधता परत परत ON करणे',1],['वायरच्या क्षमतेनुसार MCB निवडणे',0],['सारखा ट्रिप होतो म्हणून मोठा MCB बसवणे',1,'वायर तापून आग लागू शकते'],['3-पिन सॉकेटला अर्थ जोडणे',0]]},
{t:'योग्य क्रम लावा',lab:'कृती',who:'rahul',say:'जिन्याचे वायरिंग करायचे आहे. <b>क्रम</b> लावा.',type:'order',items:['लेआउट काढा व पॉइंट मार्क करा','पाइप व बॉक्स बसवा','तारा ओढा','फेज पहिल्या स्विचच्या कॉमनला जोडा','दोन्ही स्विचमध्ये दोन तारा जोडा','दुसऱ्या स्विचच्या कॉमनपासून दिव्याला तार द्या','दिव्याला न्यूट्रल जोडा','कंटिन्युइटी व इन्सुलेशन तपासून सप्लाय द्या']},
{t:'चाचणी',lab:'चाचणी',who:'mistri',say:'<b>6 प्रश्न</b>. हे CBT मध्ये वारंवार येतात.',type:'quiz',qs:[
{src:'CBT',q:'What is the expansion of MCB?',m:'MCB चे पूर्ण रूप?',o:['Maximum Current Breaker','Minimum Current Breaker','Minute Control Breaker','Miniature Circuit Breaker'],a:3,w:'लहान आकाराचा सर्किट ब्रेकर.'},
{src:'सराव',q:'How many two way switches with an intermediate switch are used to control one lamp from three different places?',m:'तीन ठिकाणांहून एक दिवा चालवायला इंटरमीडिएटसोबत किती टू-वे स्विच?',o:['1','2','3','4'],a:1,w:'दोन टोकांना टू-वे, मध्ये एक इंटरमीडिएट.'},
{src:'सराव',q:'What is the function of the bimetallic strip in an MCB?',m:'MCB मधील बायमेटल पट्टीचे काम?',o:[['Overload protection','ओव्हरलोड संरक्षण'],['Short circuit protection','शॉर्ट सर्किट संरक्षण'],['Over voltage protection','जास्त व्होल्टेज'],['Earth leakage protection','गळती']],a:0,w:'तापून वाकते. शॉर्ट सर्किटसाठी सोलेनॉइड.'},
{src:'CBT',q:'Which MCBs are designated to protect circuits with inductive loads?',m:'इंडक्टिव्ह लोडसाठी (मोटर) कोणता MCB?',o:['L series MCBs','L series and DC series MCBs','DC series MCBs','G series MCBs'],a:3,w:'मोटर सुरू होताना जास्त करंट घेते.'},
{src:'सराव',q:'What is the fusing factor for a rewireable fuse?',m:'रीवायरेबल फ्यूजचा फ्यूझिंग फॅक्टर?',o:['1.1','1.4','2.1','2.5'],a:1,w:'फ्यूझिंग करंट ÷ रेटेड करंट.'},
{src:'सराव',q:'What is the purpose of tin coating on copper fuse wire?',m:'फ्यूज वायरवर टिनचा थर कशासाठी?',o:[['Withstand high temperature','जास्त तापमान सहन'],['Increase the fusing factor','फ्यूझिंग फॅक्टर वाढवणे'],['Prevent oxidation','ऑक्सिडेशन रोखणे'],['Increase the strength','मजबुती वाढवणे']],a:2,w:'तांब्यावर हिरवा थर येत नाही.'}]}],
end:'जिना: <b>2 टू-वे स्विच</b>, 3 ठिकाणे असतील तर मध्ये <b>इंटरमीडिएट</b>.<br>MCB: बायमेटल = ओव्हरलोड (हळू) · सोलेनॉइड = शॉर्ट सर्किट (लगेच) · स्विच नेहमी <b>फेजवर</b>.'},

earth:{t:'अर्थिंग व RCCB',steps:[
{t:'अर्थिंग नसेल तर?',lab:'प्रयोग',who:'mistri',say:'मशीनमध्ये <b>दोष निर्माण करा</b>. आधी अर्थ वायरशिवाय, मग जोडून पाहा.',type:'anim',scene:'shock'},
{t:'पाइप अर्थिंग तयार करा',lab:'करून पाहा',who:'sir',say:'खड्ड्यापासून वायरपर्यंत. <b>अर्थ रेझिस्टन्स</b> कसा कमी होतो ते पाहा.',type:'anim',scene:'pit'},
{t:'RCCB माणसाला कसे वाचवते?',lab:'आत पाहा',who:'priya',say:'जाणारा आणि येणारा करंट मोजा. <b>गळती होऊ द्या</b> आणि फरक पाहा.',type:'anim',scene:'rccb'},
{t:'एका नजरेत',lab:'शिका',who:'sir',say:'पाइप आणि प्लेट अर्थिंगमधला फरक वहीत लिहा.',type:'html',html:`${tb(['','पाइप अर्थिंग','प्लेट अर्थिंग'],[
['<b>इलेक्ट्रोड</b>','GI पाइप 38 mm, 2.5 m लांब','तांबे 60×60 cm × 3.15 mm, किंवा GI 60×60 cm × 6.3 mm'],['<b>कसे ठेवतात</b>','उभा','उभी'],['<b>भोवती</b>','कोळसा व मीठ','कोळसा व मीठ'],['<b>खर्च</b>','कमी, सोपे','जास्त']])}
<div class="grid2" style="margin-top:.8em">${box('रेझिस्टन्स कमी कसा करायचा?',ul(['इलेक्ट्रोडची <b>लांबी</b> वाढवा','खड्डा नेहमी <b>ओला</b> ठेवा','एकापेक्षा जास्त इलेक्ट्रोड <b>पॅरलल</b> जोडा','जोड घट्ट व गंजमुक्त ठेवा']),'tip')}
${box('MCB की RCCB?',ul(['<b>MCB</b> वायर व उपकरण वाचवतो','<b>RCCB</b> (30 mA) माणसाला वाचवतो','दोन्ही हवेत. RCCB वरचे <b>Test</b> बटण महिन्यातून एकदा दाबा']))}</div>`},
{t:'सुरक्षित की धोकादायक?',lab:'सुरक्षा',who:'mistri',say:'प्रत्येक गोष्ट <b>बरोबर की चूक</b> ते सांगा.',type:'tick',labels:['सुरक्षित','धोकादायक'],items:[['3-पिन प्लगचा अर्थ पिन तोडून वापरणे',1],['धातूची बॉडी असलेल्या उपकरणाला अर्थ जोडणे',0],['न्यूट्रललाच अर्थ म्हणून वापरणे',1,'न्यूट्रल तुटली तर बॉडीत फेज येते'],['उन्हाळ्यात अर्थ पिटमध्ये पाणी घालणे',0],['गॅसच्या पाइपला अर्थ जोडणे',1],['बाथरूमच्या गीझरला 30 mA RCCB लावणे',0]]},
{t:'चाचणी',lab:'चाचणी',who:'rahul',say:'<b>7 प्रश्न</b>.',type:'quiz',qs:[
{src:'CBT',q:'What is the minimum length of the earth electrode pipe?',m:'अर्थ इलेक्ट्रोड पाइपची किमान लांबी?',o:['1.5 metres','2 metres','2.5 metres','2.25 metres'],a:2,w:'2.5 मीटर.'},
{src:'CBT',q:'What will happen to the value of earth resistance, if length of the earth pipe is increased?',m:'पाइपची लांबी वाढवली तर अर्थ रेझिस्टन्स?',o:[['Increases','वाढतो'],['Infinity','अनंत'],['Remain same','तोच राहतो'],['Decreases','कमी होतो']],a:3,w:'जमिनीशी संपर्क वाढतो.'},
{src:'CBT',q:'What is the purpose of the ELCB?',m:'ELCB कशासाठी?',o:[['Control the fault circuit current','फॉल्ट करंट नियंत्रण'],['Protect the circuit from residual current','गळतीपासून संरक्षण'],['Protect the equipment from over load','ओव्हरलोड'],['Protect the circuit from short circuit','शॉर्ट सर्किट']],a:1,w:'जाणारा व येणारा करंट यातील फरक = residual current.'},
{src:'CBT',q:'How many primary windings are required in an ELCB?',m:'ELCB मध्ये किती प्रायमरी वाइंडिंग लागतात?',o:[['Three','तीन'],['Four','चार'],['One','एक'],['Two','दोन']],a:3,w:'एक फेजची, एक न्यूट्रलची.'},
{src:'CBT',q:'Why is the earth resistance value required to be kept very low?',m:'अर्थ रेझिस्टन्स फार कमी का ठेवतात?',o:[['For low voltage drop','व्होल्टेज ड्रॉप कमी'],['For low power consumption','वीज कमी लागते'],['For quick current flow','करंट पटकन जावा म्हणून'],['For easy measurement','मोजायला सोपे']],a:2,w:'मग MCB किंवा फ्यूज लगेच उडतो.'},
{src:'CBT',q:'Which instrument is used to measure earth resistance?',m:'अर्थ रेझिस्टन्स कशाने मोजतात?',o:['Earth tester','Wheatstone bridge','Ohm meter','Megger'],a:0,w:'Fall of potential पद्धतीवर चालतो.'},
{src:'CBT',q:'What is the colour code of the protective earthing conductor as per NE code?',m:'संरक्षक अर्थ वायरचा रंग?',o:[['Red','लाल'],['Green','हिरवा'],['Blue','निळा'],['Black','काळा']],a:1,w:'हिरवा किंवा हिरवा-पिवळा.'}]}],
end:'<b>अर्थ वायर</b> = करंटला सोपा रस्ता, म्हणून माणूस वाचतो.<br>पाइप 2.5 m · कोळसा + मीठ + पाणी · रेझिस्टन्स कमीत कमी · <b>30 mA RCCB</b> गळती ओळखतो.'},

trafo:{t:'ट्रान्सफॉर्मर',steps:[
{t:'Turns बदला, व्होल्टेज बदला',lab:'प्रयोग',who:'sir',say:'सेकंडरीचे turns सरकवून पाहा. मग <b>DC देऊन</b> काय होते ते बघा.',type:'anim',scene:'trafo'},
{t:'एका नजरेत',lab:'शिका',who:'priya',say:'सूत्र एकच: <b>V₁ ÷ V₂ = N₁ ÷ N₂ = I₂ ÷ I₁</b>.',type:'html',html:`<div class="grid2">${box('उदाहरण',ul(['N₁ = 500, N₂ = 50, V₁ = 240 V','V₂ = 240 × 50 ÷ 500 = <b>24 V</b>','व्होल्टेज 10 पट कमी, करंट <b>10 पट जास्त</b>']),'tip')}
${box('लॉस (Losses)',tb(['लॉस','कशाने मोजतात','कमी कसा करतात'],[['<b>Copper loss</b>','Short circuit (SC) test','जाड तार, stepped core'],['<b>Iron loss</b>','Open circuit (OC) test','लॅमिनेटेड सिलिकॉन स्टील कोअर']]))}</div>
<div style="margin-top:.8em">${tb(['मोठ्या ट्रान्सफॉर्मरचा भाग','काम'],[['<b>Conservator</b>','तेल गरम होऊन प्रसरण पावते, त्याला जागा'],['<b>Breather</b>','सिलिका जेल आत येणाऱ्या हवेतील ओलावा शोषते'],['<b>Buchholz relay</b>','आतला दोष ओळखून अलार्म किंवा ट्रिप'],['<b>Bushing</b>','तार टाकीबाहेर आणताना इन्सुलेशन']])}</div>`},
{t:'चाचणी',lab:'चाचणी',who:'mistri',say:'<b>6 प्रश्न</b>.',type:'quiz',qs:[
{src:'सराव',q:'What is the purpose of using a laminated core in a transformer?',m:'लॅमिनेटेड कोअर कशासाठी?',o:[['Reduce copper loss','कॉपर लॉस कमी'],['Reduce hysteresis loss','हिस्टेरेसिस लॉस कमी'],['Reduce mechanical loss','यांत्रिक लॉस कमी'],['Reduce eddy current loss','एडी करंट लॉस कमी']],a:3,w:'पातळ पट्ट्यांमुळे एडी करंटचा रस्ता तुटतो.'},
{src:'सराव',q:'Which loss of transformer is determined by the short circuit test?',m:'SC टेस्टने कोणता लॉस मोजतात?',o:['Copper loss','Windage loss','Hysteresis loss','Eddy current loss'],a:0,w:'OC टेस्टने आयर्न लॉस.'},
{src:'सराव',q:'What is the function of the conservator in a transformer?',m:'कॉन्झर्व्हेटरचे काम?',o:[['Prevents the moisture entry','ओलावा रोखणे'],['Transfers the heat to atmosphere','उष्णता बाहेर टाकणे'],['Allows to release internal pressure','दाब सोडणे'],['Allows expansion of oil level due to load variation','तेलाच्या प्रसरणाला जागा']],a:3,w:'लोड वाढला की तेल गरम होऊन वाढते.'},
{src:'सराव',q:'What is the condition for obtaining maximum efficiency from a transformer?',m:'सर्वाधिक कार्यक्षमता कधी?',o:['Copper loss > Iron loss','Copper loss < Iron loss','Copper loss = Iron loss','Copper loss = Eddy current loss'],a:2,w:'दोन्ही लॉस सारखे असताना.'},
{src:'सराव',q:'Calculate the voltage regulation in percentage if the no load voltage is 240 volt and full load voltage is 220 volt.',m:'नो-लोड 240 V, फुल-लोड 220 V. व्होल्टेज रेग्युलेशन?',o:['7.20%','8.30%','8.71%','9.09%'],a:3,w:'(240 − 220) ÷ 220 × 100 = 9.09%.'},
{src:'सराव',q:'A transformer has 500 primary turns and 1000 secondary turns. What is it called?',m:'प्रायमरी 500, सेकंडरी 1000 turns. हा कोणता ट्रान्सफॉर्मर?',o:['Step down','Step up','Isolation','Current transformer'],a:1,w:'सेकंडरीत व्होल्टेज दुप्पट.'}]}],
end:'<b>V₁ ÷ V₂ = N₁ ÷ N₂.</b> बदलता फ्लक्स हवा, म्हणून फक्त <b>AC</b> वर चालतो.<br>SC टेस्ट = कॉपर लॉस · OC टेस्ट = आयर्न लॉस.'},

dc:{t:'DC मोटर',steps:[
{t:'मोटर का फिरते?',lab:'प्रयोग',who:'sir',say:'हिरवे बाण म्हणजे <b>बल</b>. सप्लाय उलट करा, N-S उलट करा, मग <b>कम्युटेटर काढून</b> पाहा.',type:'anim',scene:'dcmotor'},
{t:'एका नजरेत',lab:'शिका',who:'priya',say:'कोणती मोटर <b>कुठे</b> वापरतात? CBT चा आवडता प्रश्न.',type:'html',html:`${tb(['मोटर','गुणधर्म','वापर'],[
['<b>Shunt</b>','वेग जवळजवळ स्थिर','लेथ, पंखा, पंप'],['<b>Series</b>','सुरुवातीचा टॉर्क फार जास्त. <b>लोडशिवाय कधीच चालवू नका</b>','क्रेन, ट्रेन, लिफ्ट'],['<b>Cumulative compound</b>','अचानक येणारा मोठा लोड सहन करते','पंच प्रेस, शिअरिंग मशीन, रोलिंग मिल']])}
<div class="grid2" style="margin-top:.8em">${box('फ्लेमिंगचा डावा हात (मोटर)',ul(['<b>अंगठा</b>: बल किंवा गती','<b>तर्जनी</b>: चुंबकीय क्षेत्र (N कडून S)','<b>मधले बोट</b>: करंट','तिन्ही एकमेकांना <b>90°</b> मध्ये']),'tip')}
${box('स्टार्टर का लागतो?',ul(['थांबलेल्या मोटरमध्ये <b>back emf नसतो</b>, म्हणून सुरुवातीचा करंट फार मोठा','स्टार्टर सुरुवातीला रेझिस्टन्स जोडतो','वेग वाढला की रेझिस्टन्स हळूहळू काढतो']))}</div>`},
{t:'चाचणी',lab:'चाचणी',who:'mistri',say:'<b>6 प्रश्न</b>.',type:'quiz',qs:[
{src:'CBT',q:'Which rule is used to find out the direction of rotation of a DC motor?',m:'DC मोटरची फिरण्याची दिशा कोणत्या नियमाने?',o:["Fleming's left hand rule",'Cork screw rule','End rule',"Fleming's right hand rule"],a:0,w:'डावा हात = मोटर, उजवा हात = जनरेटर.'},
{src:'CBT',q:'What is the value of the angle between fingers in Fleming’s left hand rule?',m:'या नियमात बोटांमधील कोन किती?',o:['45 degrees','40 degrees','60 degrees','Right angles (90 degrees)'],a:3,w:'तिन्ही एकमेकांना काटकोनात.'},
{src:'CBT',q:'Which type of DC motor is used for sudden application of heavy loads?',m:'अचानक मोठा लोड येणाऱ्या कामासाठी कोणती मोटर?',o:['Cumulative compound motor','Shunt motor','Series motor','Differential compound motor'],a:0,w:'उदा. पंच प्रेस.'},
{src:'सराव',q:'Which material is used for commutator segments?',m:'कम्युटेटर कशाचा बनवतात?',o:[['Copper','तांबे'],['Hard-drawn copper','हार्ड-ड्रॉन कॉपर'],['Carbon','कार्बन'],['Brass','पितळ']],a:1,w:'झीज कमी होते.'},
{src:'सराव',q:'What is the function of the commutator in a DC generator?',m:'DC जनरेटरमध्ये कम्युटेटरचे काम?',o:['To convert AC to DC','To convert DC to AC','To rotate the armature','To hold the brushes'],a:0,w:'आर्मेचरमध्ये AC तयार होते, बाहेर DC मिळते.'},
{src:'CBT',q:'Which part of a DC generator is laminated?',m:'DC जनरेटरचा कोणता भाग लॅमिनेटेड असतो?',o:['Winding','Yoke','Shaft','Armature core'],a:3,w:'एडी करंट लॉस कमी करण्यासाठी.'}]}],
end:'करंट + चुंबकीय क्षेत्र = <b>बल</b> (डावा हात). कम्युटेटर दर अर्ध्या फेरीला करंट उलटवतो.<br>दिशा बदलायची? सप्लाय <b>किंवा</b> फील्ड, फक्त एकच उलट करा.'},

ac:{t:'3-फेज इंडक्शन मोटर',steps:[
{t:'फिरते चुंबकीय क्षेत्र',lab:'प्रयोग',who:'sir',say:'जांभळा बाण म्हणजे फील्ड. <b>लोड वाढवा</b>, दोन फेज बदला, आणि एक फेज तोडून पाहा.',type:'anim',scene:'imotor'},
{t:'एका नजरेत',lab:'गणित',who:'priya',say:'दोन सूत्रे. दोन्ही CBT मध्ये <b>नक्की</b> येतात.',type:'html',html:`<div class="grid2">${box('सिंक्रोनस स्पीड',ul(['<b>Ns = 120 × f ÷ P</b>','50 Hz, 6 पोल: 120 × 50 ÷ 6 = <b>1000 rpm</b>']),'tip')}${box('स्लिप',ul(['<b>% slip = (Ns − N) ÷ Ns × 100</b>','Ns 1000, N 960: 40 ÷ 1000 × 100 = <b>4%</b>']),'tip')}</div>
<div style="margin-top:.8em">${tb(['पोल','50 Hz ला Ns'],[['2','3000 rpm'],['4','1500 rpm'],['6','1000 rpm'],['8','750 rpm']])}</div>
<div style="margin-top:.8em">${tb(['स्टार्टर','केव्हा'],[['<b>DOL</b>','लहान मोटर, साधारण 5 HP पर्यंत'],['<b>Star-delta</b>','मध्यम मोटर. सुरुवातीला स्टार: व्होल्टेज 1/√3, लाइन करंट 1/3'],['<b>Auto-transformer</b>','मोठी मोटर. कमी व्होल्टेजने सुरुवात'],['<b>Rotor resistance</b>','फक्त स्लिप-रिंग मोटर. सुरुवातीचा टॉर्क जास्त']])}</div>`},
{t:'चाचणी',lab:'चाचणी',who:'mistri',say:'<b>6 प्रश्न</b>.',type:'quiz',qs:[
{src:'सराव',q:'What is the synchronous speed of an AC 3 phase induction motor having 6 poles at a frequency of 50 Hertz?',m:'6 पोल, 50 Hz. सिंक्रोनस स्पीड?',o:['800 rpm','1000 rpm','1200 rpm','1440 rpm'],a:1,w:'120 × 50 ÷ 6 = 1000.'},
{src:'सराव',q:'Calculate the percentage slip of a 6 pole, 50 Hertz motor rotating at 960 rpm.',m:'6 पोल, 50 Hz, वेग 960 rpm. स्लिप?',o:['2%','3%','4%','5%'],a:2,w:'(1000 − 960) ÷ 1000 × 100.'},
{src:'सराव',q:'Which speed is called synchronous speed in a 3 phase induction motor?',m:'सिंक्रोनस स्पीड म्हणजे कोणता वेग?',o:[['No load speed','नो-लोड वेग'],['Full load speed','फुल-लोड वेग'],['Rotating magnetic field speed','फिरत्या फील्डचा वेग'],['Relative speed between stator and rotor','सापेक्ष वेग']],a:2,w:'रोटर नेहमी त्यापेक्षा थोडा हळू.'},
{src:'सराव',q:'What is the relation between torque and slip in an AC induction motor?',m:'टॉर्क व स्लिपचा संबंध?',o:['Slip increases, torque decreases','Slip increases, torque increases','Slip decreases, torque increases','No relation'],a:1,w:'नेहमीच्या लोडमध्ये स्लिप वाढली की टॉर्क वाढतो.'},
{src:'सराव',q:'How is the voltage received in the rotor of an induction motor?',m:'रोटरमध्ये व्होल्टेज कसे येते?',o:[['Direct connection from stator','स्टेटरला थेट जोड'],['Due to back emf in stator','स्टेटरच्या back emf मुळे'],['Direct supply to rotor','रोटरला थेट सप्लाय'],['By the transformer action of stator and rotor','ट्रान्सफॉर्मरसारख्या क्रियेने']],a:3,w:'म्हणूनच नाव "इंडक्शन" मोटर.'},
{src:'सराव',q:'How is the direction of a 3 phase induction motor reversed?',m:'3-फेज मोटरची दिशा कशी बदलतात?',o:[['By reversing any two phases','कोणत्याही दोन फेज बदलून'],['By reversing all three phases','तिन्ही फेज फिरवून'],['By reducing the voltage','व्होल्टेज कमी करून'],['By reversing the earth','अर्थ बदलून']],a:0,w:'फेज सिक्वेन्स उलटा होतो.'}]}],
end:'<b>Ns = 120f ÷ P</b> · फील्ड फिरते, रोटर मागे धावतो, फरक म्हणजे <b>स्लिप</b>.<br>दोन फेज बदला = दिशा उलट · एक फेज गेली = मोटर जळते.'}
};})();
