// Original Loughside sound bank. Run with node tools/soundscape.cjs from the project.
// All tracks are generated offline so the game only needs Godot's WAV decoder.
const fs = require('node:fs')
const rate = 22050, tau = 2 * Math.PI
const { sin, exp, round, floor, min, max, abs, pow } = Math
let seed = 33557
function rand() {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0
  return seed / 4294967296
}
const noise = () => 2 * rand() - 1
const field = seconds => new Float32Array(round(seconds * rate))
function render(name, samples, peak = 0.75) {
  let high = 0
  for (const n of samples) high = max(high, abs(n))
  const data = Buffer.alloc(44 + samples.length * 2)
  data.write('RIFF')
  data.writeUInt32LE(data.length - 8, 4)
  data.write('WAVEfmt ', 8)
  data.writeUInt32LE(16, 16)
  data.writeUInt16LE(1, 20)
  data.writeUInt16LE(1, 22)
  data.writeUInt32LE(rate, 24)
  data.writeUInt32LE(rate * 2, 28)
  data.writeUInt16LE(2, 32)
  data.writeUInt16LE(16, 34)
  data.write('data', 36)
  data.writeUInt32LE(samples.length * 2, 40)
  for (let i = 0; i < samples.length; ++i)
    data.writeInt16LE(round(32767 * peak * samples[i] / high), 44 + 2 * i)
  fs.writeFileSync('audio/' + name + '.wav', data)
}

// Add to a circular buffer so every note's tail carries across the seam.
function play(track, at, length, voice) {
  const start = round(at * rate) + track.length
  for (let i = 0; i < length * rate; ++i) {
    const t = i / rate
    track[(start + i) % track.length] += voice(t, length - t)
  }
}
function room(track, wet) {
  const taps = [[.037, .29],[.073, .22],[.13,.2],[.183,.14],[.237,.13],[.293,.08],[.363,.065],[.474,.04]]
  const dry = track.slice()
  for (const [delay, volume] of taps) {
    const d = round(rate * delay)
    let previous = 0
    for (let i = 0; i < track.length; i++) {
      previous += .32 * (dry[(i + track.length - d) % track.length] - previous)
      track[i] += previous * volume * wet
    }
  }
}

// "Two for Tea" in D. Each row is one bar in 3/4, each pair a note and its length in beats.
const chords = {
  D: [38,57,62,66,69], Df: [42,57,62,66,69], G: [43,55,59,62,69],
  A: [45,57,61,64,69], Bm: [47,54,59,62,66], Em: [40,55,59,64,67],
  Asus: [45,57,62,64,69], Ga: [45,55,59,62,67], Db: [47,57,62,66,69]
}
const verse = [
  ['D',66,1.5,69,.5,71,1], ['G',69,2,66,1], ['Df',64,1,62,1,64,1], ['A',61,2,57,1],
  ['Bm',59,1.5,62,.5,66,1], ['G',67,1,66,1,62,1], ['Em',64,2,59,.5,62,.5], ['Asus',64,2,0,1],
  ['D',66,1,69,1,74,1], ['G',71,2,69,1], ['Df',66,1.5,64,.5,62,1], ['Bm',59,2,57,1],
  ['Em',55,1,59,1,64,1], ['A',61,1,62,.5,64,.5,69,1], ['G',67,1.5,64,.5,62,1], ['D',62,2.5,0,.5]
]
const refrain = [
  ['Bm',71,2,69,.5,66,.5], ['Df',69,1,66,1,64,1], ['G',62,1.5,64,.5,67,1], ['D',66,2,69,1],
  ['Em',71,1.5,69,.5,67,1], ['Bm',66,2,62,1], ['Ga',64,1,67,1,71,1], ['A',69,2,0,1],
  ['G',74,1.5,71,.5,69,1], ['Df',69,1,66,1,64,1], ['Em',67,1.5,64,.5,62,1], ['Bm',59,2,62,1],
  ['G',67,1,66,1,62,1], ['Asus',64,1.5,62,.5,61,1], ['D',62,2,57,1], ['D',62,2,0,1]
]
function tune() {
  const beat = 60 / 76
  const song = field(64 * 3 * beat)
  function note(start, midi, length, strength, kind) {
    const hz = 440 * pow(2, (midi - 69) / 12)
    const speed = tau * hz * (1 + .00065 * noise())
    const delay = .008 * noise()
    const duration = length * beat
    const tail = kind == 'whistle' ? .18 : (kind == 'bow' ? .7 : 1.7)
    play(song, start + delay, duration + tail, (t, left) => {
      let phase = speed * t
      let tone, shape
      if (kind === 'whistle') {
        phase += .21 * sin(t * 29) * min(t * 1.7, 1) + .44 * exp(-19*t)
        tone = sin(phase) + .13 * sin(2*phase) + .045 * sin(3*phase) + .009 * noise()
        shape = (1 - exp(-18*t)) * min(1,left / .24) * (.9 + .08*sin(6*t))
      } else if (kind === 'bow') {
        tone = .63 * sin(phase) + .37 * sin(.997 * phase) + .17*sin(2.002 * phase) + .08*sin(3*phase)
        shape = (1 - exp(-3*t)) * min(1,left / .9)
      } else if (kind === 'felt') {
        tone = sin(phase) + .4 * sin(2.002*phase)*exp(-3*t) + .18*sin(3.01*phase)*exp(-4*t) + .15*sin(1.003*phase)
        shape = (1 - exp(-115*t)) * exp(-1.55*t)
      } else {
        tone = sin(phase) + .54*sin(2*phase)*exp(-3*t) + .28*sin(3*phase)*exp(-5*t) + .09*sin(5*phase)*exp(-8*t)
        shape = (1 - exp(-260*t)) * exp(-2.9*t)
      }
      return strength * shape * tone * min(1,left/.07) * exp(-6*max(0,t-duration))
    })
  }
  const bars = [...verse, ...refrain, ...verse, ...refrain]
  bars.forEach(([key,...melody], i) => {
    const t = 3*i*beat
    const chord = chords[key]
    const sparse = i >= 32 && i < 40 || i >= 60
    note(t, chord[0], 2.8, .32, 'felt')
    const arp = i % 2 ? [2,3,4,3,1] : [1,2,3,2,4]
    arp.forEach((degree, k) => {
      if (sparse && k % 2 === 0 || i === 63 && k > 2) return
      note(t + beat * (.5 + k * .5), chord[degree], 1.25, .11 + .06 * rand(), 'harp')
    })
    if (i % 32 >= 8 && i < 61) {
      note(t, chord[0] + 12, 2.8, .099, 'bow')
      note(t + .045, chord[2], 2.85, .052, 'bow')
    }
    let onset = 0
    for (let j = 0; j < melody.length; j += 2) {
      const pitch = melody[j], beats = melody[j+1]
      const flute = (i >= 16 && i < 30) || (i >= 40 && i < 48)
      if (pitch !== 0 && !(i >= 32 && i < 36)) {
        note(t + beat * onset, pitch + (flute ? 12 : 0), beats * .88,
          (flute ? .19 : .32) * (.92 + .12*rand()), flute ? 'whistle' : 'felt')
      }
      onset += beats
    }
    if (i >= 48 && i < 60 && i % 2 === 1) {
      note(t + .15, chord[3]+12, 2.3, .081, 'whistle')
    }
  })
  room(song,.82)
  render('two_for_tea', song)
}
// "The Last Crossing", Niamh's reel. Eight quavers per bar, two strains.
function copperHare() {
  const pulse = 60 / 184
  const bars = [
    ['D',62,66,69,66,74,69,66,64], ['G',67,71,69,67,62,64,66,67],
    ['D',69,74,73,71,69,66,64,62], ['A',61,64,69,71,69,67,66,64],
    ['D',62,66,69,66,74,69,66,64], ['G',67,71,74,71,76,74,71,67],
    ['A',69,73,76,73,69,67,64,61], ['D',62,69,66,64,62,0,64,66],
    ['G',67,71,74,76,79,76,74,71], ['D',69,74,78,74,76,74,69,66],
    ['Bm',71,74,78,76,74,71,69,66], ['A',64,69,73,76,73,69,67,64],
    ['G',67,71,74,76,79,76,74,71], ['D',69,74,78,74,76,74,69,66],
    ['A',64,69,71,73,76,73,69,67], ['D',66,69,74,69,62,0,0,57]
  ]
  const air = field(bars.length * 8 * pulse)
  bars.forEach(([key,...notes], bar) => {
    const chord = chords[key]
    notes.forEach((midi,i) => {
      const at = (bar*8+i+(i%2)*.055)*pulse
      const speed = n => tau*440*pow(2,(n-69)/12)
      if (midi) play(air,at,pulse*1.09,(t,left)=>{
        const p = speed(midi)*t + .13*sin(32*t) + .38*exp(-25*t)
        const bow = sin(p)+.31*sin(2*p)+.19*sin(3*p)+.08*sin(4*p)
        return bow*min(1,t*32,left*16)*(i%2?.35:.44)
      })
      if (i%2) return
      const strings = i%4===0 ? [chord[0]] : chord.slice(1,4)
      strings.forEach((n,j)=>play(air,at+.012*j,.88,(t,left)=>{
        const p = speed(n)*t
        return (sin(p)+.38*sin(2*p)+.19*sin(3*p))*min(1,t*160,left*14)*exp(-4*t)*(i%4?.2:.59)
      }))
    })
  })
  room(air,.37)
  render('last_crossing',air,.64)
}
copperHare()
if (process.argv.includes('--hare')) process.exit(0)
if (!process.argv.includes("--evening")) tune()

// Filtered surf, overlapping swells and short, rising bubble tones.
function water() {
  const shore = field(24)
  let lo = 0, slow = 0, mid = 0
  play(shore, 0, 24, (t,left) => {
    const n = noise()
    lo += .055 * (n - lo)
    slow += .013 * (n - slow)
    mid += .4 * (n - mid)
    const swell = pow(.5+.5*sin(t*tau/4.8+.57*sin(t*tau/8)),2)
    const fine = .5+.5*sin(t*8+sin(t*2.1))
    return min(1,t*4,left*4) * ((lo-slow)*(.72+.52*swell) + (mid-lo)*(.023+.09*swell+.021*fine))
  })
  for(let i=0;i<20;i++) {
    const start = rand()*24
    const strength = .1+.9*rand()
    let low = 0
    play(shore,start,1.15,(t,left)=>{
      low+=.17*(noise()-low)
      return strength*low*min(1,t*9)*exp(-3.2*t)*min(1, left*6)
    })
    for(let j=0;j<26;j++) {
      const hz = 290 + rand()**2 * 1600
      const v = (.015+.08*rand())*strength
      play(shore,start+.75*rand(),.11,(t,left)=>v*sin(tau*hz*t*(1+1.65*t))*exp(-52*t)*min(1,t*1000,left*100))
    }
  }
  render('shore',shore)
}
function rain() {
  const drops=field(14)
  let low = 0
  play(drops,0,14,(t,left)=>{
    const n=noise()
    low+=.12*(n-low)
    return min(1,t*7,left*7)*(.6*low + .13*n)
  })
  for(let i=0;i<1800;i++){
    const hz=rand()*2500+470
    const v=.06+rand()**3*.36
    play(drops,rand()*14,.067,(t,left)=>v*(sin(t*tau*hz)+noise())*exp(-83*t)*min(1,t*990,left*200))
  }
  render('rain',drops)
}
function foley() {
  const crack=field(2.5)
  let bass=0
  play(crack,0,2.4,(t,left)=>{
    bass+=.037*(noise()-bass)
    return min(1,t*250,left*5)*(bass*2*exp(-1.7*t)+noise()*.14*exp(-6*t))
  })
  for(let i=0;i<40;i++){
    let hz=120+rand()*1000, a=rand()**2
    play(crack,a*1.2,.24,(t,left)=>min(1,t*800,left*30)*(.24-.12*a)*(sin(t*tau*hz)+noise())*exp(-23*t))
  }
  room(crack,.6)
  render('bricks',crack)
  const chime=field(3)
  for (let [partial,gain] of [[1,.42],[2,.29],[2.4,.1],[3,.09],[4.12,.06],[5.4,.05]]) {
    play(chime,0,2.95,(t,left)=>gain*min(1,t*400,left*2)*exp(-1.25*t*partial**.5)*sin(tau*293.66*partial*t))
  }
  render('bell',chime)
  const chop=field(.45)
  play(chop,0,.44,(t,left)=>min(1,t*700,left*30)*(noise()*.72*exp(-48*t)+exp(-23*t)*(.7*sin(tau*t*(180+48*exp(-45*t)))+.24*sin(tau*t*392))))
  render('chop',chop)
  const splash=field(.68)
  let smooth=0
  play(splash,0,.66,(t,left)=>{
    smooth+=.37*(noise()-smooth)
    return smooth*exp(-5*t)*min(1,t*100,left*10)
  })
  for(let i=0;i<48;i++){
    const f=360+rand()*1650
    play(splash,rand()*.42,.1,(t,left)=>.14*min(1,t*900,left*110)*exp(-62*t)*sin(tau*t*f*(1+2*t)))
  }
  render('splash',splash)
  const coins=field(.7)
  for(const [at,hz] of [[.005,659.25],[.085,880]]) {
    play(coins,at,.59,(t,left)=>min(1,t*200,left*12)*exp(-9*t)*(sin(tau*t*hz)+.26*sin(tau*t*hz*2)))
  }
  render('till',coins)
}
if (!process.argv.includes("--evening")) {
  water()
  rain()
  foley()
}

// "The Last Light" — four changing phrases on a quiet plucked zither with a low drone.
function evening() {
  const pulse = .96
  const piece = field(24 * 4 * pulse)
  const sequence = [
    ['Bm',66,62,59,0],['G',62,0,59,55],['D',57,62,66,0],['A',64,0,61,0],
    ['Bm',62,59,54,0],['Em',55,59,64,0],['Asus',62,0,64,69],['A',61,0,0,0],
    ['G',71,0,67,62],['D',69,66,0,64],['Em',67,0,64,59],['Bm',66,0,62,0],
    ['G',62,59,0,57],['Df',57,0,62,66],['A',64,61,0,57],['D',62,0,0,0],
    ['Db',0,0,0,0],['G',0,0,0,0],['D',0,0,0,0],['A',0,0,0,0],
    ['Em',59,64,67,0],['G',62,0,59,0],['Asus',57,0,62,64],['A',61,0,0,0]
  ]
  function pluck(at, pitch, velocity) {
    const hz = 440 * 2 ** ((pitch-69)/12)
    play(piece,at,4,(t,left)=>{
      const x = t * tau * hz
      const attack = 1 - exp(-55*t)
      const tone = sin(x) + .25*sin(1.002*x) + .3*sin(2.003*x)*exp(-t) + .08*sin(4.01*x)*exp(-3*t)
      return velocity * attack * tone * exp(-1.48*t) * min(1, left*3)
    })
  }
  sequence.forEach(([key,...notes],i)=>{
    const start = i*4*pulse
    const chord = chords[key]
    pluck(start,chord[0],.21)
    for (let j=0;j<4;j++) {
      if(notes[j]) pluck(start + j*pulse, notes[j]+12, .21 + .03*rand())
      if(j !== 2 || !notes[j]) pluck(start + (j+.5)*pulse, chord[[1,2,4,3][j]],.08)
    }
    for (const degree of [0,2]) {
      const hz = 440*2**((chord[degree]-69)/12)
      play(piece,start-.4,5.1,(t,left)=>{
        const x = t * tau * hz
        return (.075*sin(x)+.04*sin(1.003*x)+.021*sin(2*x))*min(1,t/1.5,left/1.6)
      })
    }
  })
  room(piece,1.3)
  render('last_light',piece,.59)
}
function fireplace() {
  const bed = field(13)
  let low = 0, bass = 0
  play(bed,0,13,(t,left)=>{
    low+=.032*(noise()-low)
    bass+=.011*(low-bass)
    return (.68*low+.65*bass)*min(1,t*3,left*3)*(.83+.16*sin(t*4.8+sin(t*12)))
  })
  for(let i=0;i<180;i++){
    const at = rand()*13
    const loudness = .07+.75*rand()**3
    let filtered=0
    play(bed,at,.09,(t,left)=>{
      filtered+=.75*(noise()-filtered)
      return loudness*filtered*exp(-155*t)*min(1,t*2100,left*120)
    })
  }
  render('hearth',bed)
}
seed = 52554
fireplace()
evening()
