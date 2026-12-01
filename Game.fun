
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Coin Quest</title>

<style>
*{box-sizing:border-box}
<body>{
 margin:0;
 background:#101827;
 color:white;
 font-family:Arial,sans-serif;
 text-align:center;
 padding:12px;
 overflow:auto;
}
h1{color:#ffd43b;margin:10px}
button{
 background:#ffd43b;
 color:#101827;
 border:0;
 border-radius:10px;
 padding:12px 18px;
 font-size:17px;
 font-weight:bold;
 margin:5px;
 cursor:pointer;
}
button:active{transform:scale(.97)}
#top{
 display:flex;
 justify-content:center;
 flex-wrap:wrap;
 gap:10px;
 margin:10px;
}
#game{
 display:block;
 background:#182c46;
 border:2px solid #526a87;
 border-radius:12px;
 margin:10px auto;
 width:min(95vw,480px);
 height:auto;
 aspect-ratio:1/1;
}
#controls{
 display:flex;
 width:min(95vw,480px);
 margin:10px auto;
 gap:12px;
}
.controlBtn{
 flex:1;
 height:75px;
 margin:0;
 font-size:24px;
 touch-action:none;
 user-select:none;
}
#message{
 color:#ffd43b;
 font-size:18px;
 font-weight:bold;
 min-height:28px;
 margin:8px;
}
#quizBox,#shopBox{
 display:none;
 background:#253650;
 border:2px solid #ffd43b;
 border-radius:12px;
 padding:15px;
 width:min(95vw,480px);
 margin:12px auto;
}
#quizBox button,#shopBox button{
 display:block;
 width:90%;
 margin:8px auto;
}
</style>
</head>

<body>

<h1>🪙 COIN QUEST</h1>

<div id="top">
 <span id="stats">Level: 1 | Score: 0/12 | Coins: 0</span>
</div>

<div id="entry">
 <h2>Welcome to Coin Quest!</h2>
 <p>Catch the falling coins and complete 100 levels!</p>
 <button onclick="startGame()">▶ START GAME</button>
 <button onclick="openShop()">🛒 SHOP</button>
</div>

<div id="message">Press Start Game to play!</div>

<canvas id="game" width="480" height="480"></canvas>

<div id="controls">
 <button class="controlBtn" id="left">◀ LEFT</button>
 <button class="controlBtn" id="right">RIGHT ▶</button>
</div>

<div id="quizBox">
 <h2 id="quizTitle">Level Quiz</h2>
 <p id="question"></p>
 <div id="answers"></div>
 <p id="quizResult"></p>
 <button onclick="nextLevel()" id="nextBtn" style="display:none">NEXT LEVEL</button>
</div>

<div id="shopBox">
 <h2>🛒 Basket Shop</h2>
 <p id="wallet">Coins: 0</p>
 <div id="shopItems"></div>
 <button onclick="closeShop()">CLOSE SHOP</button>
</div>

<script>
const canvas=document.getElementById("game");
const ctx=canvas.getContext("2d");

let level=1;
let score=0;
let target=12;
let wallet=0;
let running=false;
let coins=[];
let basket={x:200,y:430,w:80,h:22};
let selectedSkin=0;
let lastSpawn=0;

const skins=[
 {name:"Blue",color:"#4da6ff",price:0},
 {name:"Red",color:"#ff5252",price:20},
 {name:"Green",color:"#55ef75",price:40},
 {name:"Purple",color:"#bb77ff",price:60},
 {name:"Gold",color:"#ffd43b",price:100},
 {name:"Pink",color:"#ff80ab",price:150},
 {name:"White",color:"#ffffff",price:200}
];

let owned=[0];

const languages={
 English:{
  start:"▶ START GAME",
  welcome:"Welcome to Coin Quest!",
  catch:"Catch the falling coins and complete 100 levels!",
  correct:"Correct Answer!",
  wrong:"Wrong Answer!",
  next:"NEXT LEVEL",
  level:"Level",
  score:"Score",
  coins:"Coins",
  shop:"🛒 SHOP",
  close:"CLOSE SHOP",
  question:"Solve this:",
  reward:" +5 Coins!",
  gameover:"GAME OVER! Press Start Game to restart.",
  completed:"YOU COMPLETED ALL 100 LEVELS!"
 },
 Bangla:{
  start:"▶ গেম শুরু",
  welcome:"Coin Quest-এ স্বাগতম!",
  catch:"কয়েন ধরো এবং ১০০ লেভেল শেষ করো!",
  correct:"সঠিক উত্তর!",
  wrong:"ভুল উত্তর!",
  next:"পরবর্তী লেভেল",
  level:"লেভেল",
  score:"স্কোর",
  coins:"কয়েন",
  shop:"🛒 দোকান",
  close:"দোকান বন্ধ",
  question:"সমাধান করো:",
  reward:" +৫ কয়েন!",
  gameover:"গেম শেষ! আবার শুরু করো।",
  completed:"১০০ লেভেল সম্পন্ন!"
 },
 Hindi:{
  start:"▶ गेम शुरू",
  welcome:"Coin Quest में स्वागत है!",
  catch:"सिक्के पकड़ो और 100 स्तर पूरे करो!",
  correct:"सही जवाब!",
  wrong:"गलत जवाब!",
  next:"अगला स्तर",
  level:"स्तर",
  score:"स्कोर",
  coins:"सिक्के",
  shop:"🛒 दुकान",
  close:"दुकान बंद",
  question:"हल करो:",
  reward:" +5 सिक्के!",
  gameover:"गेम खत्म! फिर से शुरू करो।",
  completed:"100 स्तर पूरे!",
 },
 Spanish:{
  start:"▶ INICIAR",
  welcome:"¡Bienvenido a Coin Quest!",
  catch:"¡Atrapa monedas y completa 100 niveles!",
  correct:"¡Respuesta correcta!",
  wrong:"¡Respuesta incorrecta!",
  next:"SIGUIENTE NIVEL",
  level:"Nivel",
  score:"Puntos",
  coins:"Monedas",
  shop:"🛒 TIENDA",
  close:"CERRAR",
  question:"Resuelve:",
  reward:" +5 monedas!",
  gameover:"¡Juego terminado!",
  completed:"¡COMPLETASTE 100 NIVELES!"
 },
 French:{
  start:"▶ COMMENCER",
  welcome:"Bienvenue dans Coin Quest!",
  catch:"Attrape les pièces et termine 100 niveaux!",
  correct:"Bonne réponse!",
  wrong:"Mauvaise réponse!",
  next:"NIVEAU SUIVANT",
  level:"Niveau",
  score:"Score",
  coins:"Pièces",
  shop:"🛒 BOUTIQUE",
  close:"FERMER",
  question:"Résous:",
  reward:" +5 pièces!",
  gameover:"PARTIE TERMINÉE!",
  completed:"100 NIVEAUX TERMINÉS!"
 },
 Arabic:{
  start:"▶ ابدأ اللعبة",
  welcome:"مرحبًا بك في Coin Quest!",
  catch:"اجمع العملات وأكمل 100 مستوى!",
  correct:"إجابة صحيحة!",
  wrong:"إجابة خاطئة!",
  next:"المستوى التالي",
  level:"المستوى",
  score:"النقاط",
  coins:"العملات",
  shop:"🛒 المتجر",
  close:"إغلاق",
  question:"حل:",
  reward:" +5 عملات!",
  gameover:"انتهت اللعبة!",
  completed:"أكملت 100 مستوى!"
 },
 Japanese:{
  start:"▶ ゲーム開始",
  welcome:"Coin Questへようこそ!",
  catch:"コインを集めて100レベルをクリア!",
  correct:"正解!",
  wrong:"不正解!",
  next:"次のレベル",
  level:"レベル",
  score:"スコア",
  coins:"コイン",
  shop:"🛒 ショップ",
  close:"閉じる",
  question:"計算して:",
  reward:" +5 コイン!",
  gameover:"ゲームオーバー!",
  completed:"100レベルクリア!"
 }
};

let lang="English";

function T(key){
 return languages[lang][key]||languages.English[key];
}

function updateStats(){
 document.getElementById("stats").textContent=
 T("level")+": "+level+" | "+T("score")+": "+score+"/"+target+" | "+T("coins")+": "+wallet;
}

function startGame(){
 level=1;
 score=0;
 target=12;
 coins=[];
 basket.x=200;
 running=true;
 lastSpawn=0;

 document.getElementById("entry").style.display="none";
 document.getElementById("quizBox").style.display="none";
 document.getElementById("shopBox").style.display="none";
 document.getElementById("message").textContent="";

 updateStats();
 spawnCoin();
 requestAnimationFrame(loop);
}

function spawnCoin(){
 coins.push({
  x:Math.random()*440+20,
  y:-20,
  r:12,
  speed:3
 });
}

function draw(){
 ctx.clearRect(0,0,480,480);

 // Coins
 coins.forEach(c=>{
  ctx.beginPath();
  ctx.fillStyle="#ffd43b";
  ctx.shadowColor="#ffcc00";
  ctx.shadowBlur=10;
  ctx.arc(c.x,c.y,c.r,0,Math.PI*2);
  ctx.fill();
  ctx.shadowBlur=0;
 });

 // Basket
 ctx.fillStyle=skins[selectedSkin].color;
 ctx.fillRect(basket.x,basket.y,basket.w,basket.h);
 ctx.fillRect(basket.x+10,basket.y-8,basket.w-20,8);
}

function loop(time){
 if(!running)return;

 if(!lastSpawn)lastSpawn=time;

 if(time-lastSpawn>=2000){
  spawnCoin();
  lastSpawn=time;
 }

 coins.forEach(c=>c.y+=c.speed);

 // Catch coins
 for(let i=coins.length-1;i>=0;i--){
  let c=coins[i];
  if(c.y+c.r>=basket.y &&
     c.x>=basket.x &&
     c.x<=basket.x+basket.w){
   score++;
   coins.splice(i,1);
   updateStats();

   if(score>=target){
    running=false;
    showQuiz();
    return;
   }
  }
 }

 // Remove coins below screen
 coins=coins.filter(c=>c.y<500);

 draw();
 requestAnimationFrame(loop);
}

function moveBasket(dir){
 basket.x+=dir*25;
 basket.x=Math.max(0,Math.min(480-basket.w,basket.x));
}

document.addEventListener("keydown",e=>{
 if(e.key==="ArrowLeft")moveBasket(-1);
 if(e.key==="ArrowRight")moveBasket(1);
});

function holdButton(btn,dir){
 btn.addEventListener("pointerdown",e=>{
  e.preventDefault();
  moveBasket(dir);
 });
}

holdButton(document.getElementById("left"),-1);
holdButton(document.getElementById("right"),1);

// Quiz generation
function makeQuestion(L){
 let a,b,answer,op;

 if(L<=10){
  a=L+5;
  b=L+3;
  op="+";
  answer=a+b;
 }else if(L<=25){
  a=L+10;
  b=L+4;
  op="-";
  answer=a-b;
 }else if(L<=50){
  a=L+5;
  b=L+3;
  op="×";
  answer=a*b;
 }else if(L<=75){
  a=L+20;
  b=L+5;
  op="+";
  answer=a+b;
 }else{
  a=L+10;
  b=L-5;
  op="×";
  answer=a*b;
 }

 return {a,b,op,answer};
}

function showQuiz(){
 document.getElementById("quizBox").style.display="block";
 document.getElementById("quizTitle").textContent="Level "+level+" Quiz";

 let q=makeQuestion(level);
 document.getElementById("question").textContent=
 T("question")+" "+q.a+" "+q.op+" "+q.b+" = ?";

 let options=new Set([q.answer]);
 while(options.size<4){
  options.add(q.answer+Math.floor(Math.random()*20)-10);
 }
 let arr=[...options].sort(()=>Math.random()-.5);

 document.getElementById("answers").innerHTML="";
 document.getElementById("quizResult").textContent="";
 document.getElementById("nextBtn").style.display="none";

 arr.forEach(n=>{
  let btn=document.createElement("button");
  btn.textContent=n;
  btn.onclick=()=>{
   document.getElementById("answers").innerHTML="";
   if(n===q.answer){
    wallet+=5;
    document.getElementById("quizResult").textContent=T("correct")+T("reward");
   }else{
    document.getElementById("quizResult").textContent=
    T("wrong")+" Answer: "+q.answer;
   }
   document.getElementById("nextBtn").style.display="block";
  };
  document.getElementById("answers").appendChild(btn);
 });
}

function nextLevel(){
 level++;

 if(level>100){
  document.getElementById("quizBox").style.display="none";
  document.getElementById("message").textContent=T("completed");
  document.getElementById("entry").style.display="block";
  running=false;
  return;
 }

 score=0;
 target=10+level*2;
 coins=[];
 basket.x=200;
 lastSpawn=0;
 running=true;

 document.getElementById("quizBox").style.display="none";
 document.getElementById("message").textContent="";
 updateStats();
 spawnCoin();
 requestAnimationFrame(loop);
}

// Shop
function openShop(){
 running=false;
 document.getElementById("shopBox").style.display="block";
 document.getElementById("wallet").textContent=T("coins")+": "+wallet;
 renderShop();
}

function closeShop(){
 document.getElementById("shopBox").style.display="none";
}

function renderShop(){
 let box=document.getElementById("shopItems");
 box.innerHTML="";

 skins.forEach((s,i)=>{
  let btn=document.createElement("button");

  if(owned.includes(i)){
   btn.textContent=s.name+
    (selectedSkin===i?" (Selected)":" (Use)");
   btn.onclick=()=>{
    selectedSkin=i;
    renderShop();
    draw();
   };
  }else{
   btn.textContent=s.name+" - "+s.price+" Coins";
   btn.onclick=()=>{
    if(wallet>=s.price){
     wallet-=s.price;
     owned.push(i);
     selectedSkin=i;
     renderShop();
     updateStats();
    }else{
     alert("Not enough coins!");
    }
   };
  }

  box.appendChild(btn);
 });
}

// Language selector
let selector=document.createElement("select");
selector.style.padding="10px";
selector.style.borderRadius="8px";
selector.style.margin="5px";

Object.keys(languages).forEach(l=>{
 let opt=document.createElement("option");
 opt.value=l;
 opt.textContent=l;
 selector.appendChild(opt);
});

selector.onchange=()=>{
 lang=selector.value;
 document.querySelector("#entry button").textContent=T("start");
 document.querySelector("#entry h2").textContent=T("welcome");
 document.querySelector("#entry p").textContent=T("catch");
 updateStats();
};

document.getElementById("top").appendChild(selector);

draw();
updateStats();
</script>
</body>
</html>
