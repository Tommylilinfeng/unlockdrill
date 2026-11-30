import { Link } from 'react-router-dom';
import { useTitle } from '../lib/useTitle';
import './FieldClub.css';

const assets = import.meta.env.BASE_URL + 'field-club/';
const hasLogin = Boolean(import.meta.env.VITE_SUPABASE_URL && import.meta.env.VITE_SUPABASE_ANON_KEY);

export default function FieldClub() {
  useTitle('UnlockDrill · SAT Field Notes Club');
  return <div className="field-club">
    <a className="skip-link" href="#club-main">Skip to content</a>
    <header className="club-nav"><div className="club-wrap">
      <Link className="club-logo" to="/" aria-label="UnlockDrill home"><img src={assets+'pip.svg'} alt="" />UnlockDrill</Link>
      <nav aria-label="Main navigation"><a href="#subjects">Subjects</a><Link className="club-login" to={hasLogin ? '/signin?next=/lesson' : '/lesson'}>{hasLogin ? 'Log in' : 'Practice'}</Link></nav>
    </div></header>
    <main id="club-main">
      <section className="club-wrap club-hero">
        <div className="club-hero-copy">
          <p className="club-series"><span aria-hidden="true">✦</span> Field Notes Club</p>
          <h1>Your SAT <br/>adventure <br/><em>starts here.</em></h1>
          <p className="club-intro">Join Pip and friends for bite-sized Math and Reading lessons. Two questions, a little practice, and a new skill to explore.</p>
          <div className="club-actions"><Link to="/join" className="club-primary">Get started <span aria-hidden="true">→</span></Link><Link className="club-sample" to="/lesson">Try a lesson</Link></div>
        </div>
        <div className="club-landscape" role="img" aria-label="Pip the backpack, Dot the compass and Finch the pencil exploring a mountain trail">
          <img className="club-terrain" src={assets+'trail.svg'} alt=""/>
          <img className="club-guide" src={assets+'pip.svg#welcome'} alt=""/>
          <img className="club-navigator" src={assets+'dot.svg'} alt=""/>
          <img className="club-scribe" src={assets+'finch.svg'} alt=""/>
        </div>
      </section>
      <section id="subjects" className="club-trails"><div className="club-wrap">
        <h2>Pick your trail.</h2>
        <div className="club-trail-grid">
          <Link className="club-trail math" to="/join?subject=math"><div className="club-art"><img src={assets+'dot.svg'} alt="Dot the compass"/></div><div className="club-trail-copy"><h3>Math</h3><p>Find your bearings with linear equations and slope.</p></div><span className="club-arrow" aria-hidden="true">→</span></Link>
          <Link className="club-trail reading" to="/join?subject=reading"><div className="club-art"><img src={assets+'finch.svg'} alt="Finch the pencil"/></div><div className="club-trail-copy"><h3>Reading &amp; Writing</h3><p>Explore words in context and connect ideas with transitions.</p></div><span className="club-arrow" aria-hidden="true">→</span></Link>
        </div>
      </div></section>
    </main>
    <footer className="club-wrap club-footer"><span>UnlockDrill · Field Notes Club</span><nav aria-label="More information"><Link to="/setup">Optional iPhone Shortcut</Link><Link to="/privacy">Privacy</Link></nav><small>For learners 18 and over. Independent SAT practice. Not affiliated with College Board.</small></footer>
  </div>;
}
