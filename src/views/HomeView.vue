<template>
  <div class="home">
    <section class="hero">
      <h1>Hot Pawn</h1>
      <p>Un seul coup par joueur. Une partie infinie.</p>
      <router-link to="/play" class="btn-primary" style="display:inline-block;padding:0.8rem 2rem;border-radius:6px;font-size:1.1rem;margin-top:1.5rem;">
        Jouer maintenant
      </router-link>
    </section>

    <section class="how-it-works card" style="margin-top:3rem">
      <h2>Comment ça marche ?</h2>
      <div class="steps">
        <div class="step">
          <span class="step-num">1</span>
          <p>Tu cliques sur <strong>Jouer</strong></p>
        </div>
        <div class="step">
          <span class="step-num">2</span>
          <p>On te donne une partie en cours</p>
        </div>
        <div class="step">
          <span class="step-num">3</span>
          <p>Tu joues <strong>un seul coup</strong></p>
        </div>
        <div class="step">
          <span class="step-num">4</span>
          <p>Un autre joueur continue après toi</p>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
.hero { text-align: center; padding: 4rem 0; }
.hero h1 { font-size: 3rem; color: #e94560; }
.hero p { font-size: 1.3rem; margin-top: 1rem; color: #aaa; }
.how-it-works h2 { margin-bottom: 1.5rem; }
.steps { display: flex; gap: 1.5rem; flex-wrap: wrap; }
.step { flex: 1; min-width: 150px; text-align: center; }
.step-num {
  display: inline-flex; align-items: center; justify-content: center;
  width: 2.5rem; height: 2.5rem; border-radius: 50%;
  background: #e94560; font-size: 1.2rem; font-weight: bold; margin-bottom: 0.5rem;
}
</style>
