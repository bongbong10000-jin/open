import { useEffect, useRef, useState } from 'react'
import content from '../public/site-content.json'
import './App.css'

const groups = content.groups as [string, string, [string, string, string][]][]
const pages = [...groups.flatMap(([, , items]) => items), ...content.extra]
const asset = (name: string) => import.meta.env.BASE_URL + name
const link = (id: string) => '#/' + (id === 'home' ? '' : id)
const readRoute = () => location.hash.slice(2) || 'home'
const icons: Record<string, string> = {
  building: 'M3 21h18M5 21V9h14v12M3 9l9-6 9 6M9 12v6m6-6v6',
  briefcase: 'M3 8h18v12H3zM8 8V5h8v3M3 13h18m-10 0v2h2v-2',
  users: 'M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2m20 0v-2a4 4 0 0 0-3-4m-3-11a4 4 0 0 1 0 8M13 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0',
  message: 'M21 16a2 2 0 0 1-2 2H8l-5 3V5h18zM7 9h10m-10 4h7',
  calendar: 'M4 6h16v15H4zM4 11h16M8 3v5m8-5v5m-8 7h2m4 0h2',
  photo: 'M3 5h18v14H3zM3 16l6-5 4 4 3-2 5 4M16 9h1',
  lock: 'M5 11h14v10H5zM8 11V7a4 4 0 0 1 8 0v4m-4 4v2',
  sun: 'M12 2v2m0 16v2M2 12h2m16 0h2M5 5l2 2m10 10 2 2M5 19l2-2M17 7l2-2M17 12a5 5 0 1 1-10 0 5 5 0 0 1 10 0',
}
function Icon({ name }: { name: string }) {
  return <svg aria-hidden="true" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.65" strokeLinejoin="round" strokeLinecap="round"><path d={icons[name]} /></svg>
}

function DemoForm({ id, title }: { id: string; title: string }) {
  const [submitted, setSubmitted] = useState(false)
  return <form className="demo-form" onSubmit={e => { e.preventDefault(); setSubmitted(true) }}>
    {(id === 'join' || id === 'contact') && <label>이름<input required autoComplete="name" /></label>}
    <label>이메일<input required type="email" autoComplete="email" /></label>
    {id === 'contact' ? <><label>제목<input required /></label><label>문의 내용<textarea required rows={5} /></label></> :
      <label>비밀번호<input required type="password" autoComplete={id === 'join' ? 'new-password' : 'current-password'} /></label>}
    <button className="primary">{id === 'contact' ? '문의 양식 확인' : title}</button>
    {submitted && <p role="status">입력 항목을 확인했습니다. 미리보기에서는 입력 정보가 저장되거나 전송되지 않습니다.</p>}
  </form>
}

export default function App() {
  const [route, setRoute] = useState(readRoute)
  const [menu, setMenu] = useState(false)
  const [expanded, setExpanded] = useState('')
  const [contrast, setContrast] = useState(false)
  const [scale, setScale] = useState(100)
  const [board, setBoard] = useState('notices')
  const main = useRef<HTMLElement>(null)
  useEffect(() => {
    const change = () => {
      setRoute(readRoute()); setMenu(false); setExpanded('')
      window.scrollTo(0, 0)
      requestAnimationFrame(() => main.current?.focus({ preventScroll: true }))
    }
    window.addEventListener('hashchange', change)
    return () => window.removeEventListener('hashchange', change)
  }, [])
  useEffect(() => {
    document.documentElement.style.fontSize = scale + '%'
    document.documentElement.dataset.contrast = contrast ? 'on' : 'off'
  }, [scale, contrast])
  const group = groups.find(([id, , items]) => id === route || items.some(([itemId]) => itemId === route))
  const page = pages.find(([id]) => id === route)
  const title = page?.[1] ?? group?.[1] ?? (route === 'home' ? '홈' : '페이지를 찾을 수 없습니다')
  useEffect(() => { document.title = route === 'home' ? content.name : title + ' | ' + content.name }, [route, title])
  const updates = groups.find(([id]) => id === 'updates')![2]
  const selected = updates.find(([id]) => id === board)!

  return <>
    <a className="skip" href="#main-content" onClick={e => { e.preventDefault(); main.current?.focus() }}>본문 바로가기</a>
    <header>
      <div className="utility"><div className="container utility-inner"><span>장애인과 기업이 함께하는 성동</span><div className="access">
        <span>글자 크기</span>
        <button disabled={scale <= 90} onClick={() => setScale(scale - 10)} aria-label="글자 크기 축소">−</button>
        <button onClick={() => setScale(100)} aria-label="글자 크기 초기화">{scale}%</button>
        <button disabled={scale >= 150} onClick={() => setScale(scale + 10)} aria-label="글자 크기 확대">+</button>
        <button aria-pressed={contrast} onClick={() => setContrast(!contrast)}><Icon name="sun" />고대비</button>
      </div></div></div>
      <div className="container header-main">
        <a className="brand" href={link('home')}><span className="brand-mark">{content.logo ? <img src={asset(content.logo)} alt="" /> : <Icon name="users" />}</span><span><strong>한국장애인기업협회</strong><small>성동구지회</small></span></a>
        <div className="account"><a className="outline" href={link('login')}>로그인</a><a className="primary" href={link('join')}>회원가입</a></div>
        <button className="menu-toggle outline" aria-expanded={menu} aria-controls="site-nav" onClick={() => setMenu(!menu)}>{menu ? '✕' : '☰'} 메뉴</button>
      </div>
      <nav id="site-nav" className={menu ? 'nav open' : 'nav'} aria-label="주 메뉴" onKeyDown={e => { if (e.key === 'Escape') {
        e.currentTarget.querySelector<HTMLButtonElement>('button[aria-expanded="true"]')?.focus()
        setExpanded('')
      } }}>
        <div className="container nav-inner">
          <a className={route === 'home' ? 'nav-home active' : 'nav-home'} href={link('home')} aria-current={route === 'home' ? 'page' : undefined}>홈</a>
          {groups.map(([id, label, items]) => <div className="nav-group" key={id}>
            <a className={group?.[0] === id ? 'active' : ''} href={link(id)} aria-current={route === id ? 'page' : undefined}>{label}</a>
            <button aria-label={label + ' 하위 메뉴'} aria-controls={'nav-' + id} aria-expanded={expanded === id} onClick={() => setExpanded(expanded === id ? '' : id)}>⌄</button>
            <div className="dropdown" id={'nav-' + id} hidden={expanded !== id}>{items.map(([itemId, name]) => <a key={itemId} href={link(itemId)} aria-current={route === itemId ? 'page' : undefined}>{name}</a>)}</div>
          </div>)}
          <div className="mobile-account"><a href={link('login')}>로그인</a><a href={link('join')}>회원가입</a></div>
        </div>
      </nav>
    </header>
    <main ref={main} tabIndex={-1} id="main-content">
      {route === 'home' ? <>
        <section className="hero">
          <div className="hero-copy"><div className="hero-copy-inner"><p className="hero-kicker"><span /> 한국장애인기업협회 성동구지회</p><h1>{content.heroTitle.endsWith('더 나은 미래') ? <>{content.heroTitle.slice(0, -'더 나은 미래'.length)}<em>더 나은 미래</em></> : content.heroTitle}</h1><p className="hero-sub">{content.heroSubtitle}</p><a className="hero-button" href={link('about')}>협회 소개 보기</a></div></div>
          <div className="hero-image"><img src={asset(content.hero)} alt={content.heroAlt} />{content.heroLabel && <span>{content.heroLabel}</span>}</div>
        </section>
        <div className="container home-content">
          <section aria-labelledby="quick-title"><h2 id="quick-title">주요 서비스</h2><div className="services">{content.services.map(([id, name, desc, icon]) =>
            <a className="service" href={link(id)} key={id}><span className="service-icon"><Icon name={icon} /></span><span><strong>{name}</strong><small>{desc}</small></span></a>)}</div></section>
          <div className="news-grid">
            <section className="panel" aria-labelledby="updates-title"><div className="panel-heading"><h2 id="updates-title">알림마당</h2><a href={link(selected[0])}>{selected[1]} 전체보기</a></div>
              <div className="board-switch" role="group" aria-label="소식 종류">{updates.map(([id, name]) => <button key={id} aria-pressed={board === id} onClick={() => setBoard(id)}>{name}</button>)}</div>
              <div className="empty" aria-live="polite"><Icon name="message" /><p>{selected[2]}</p></div>
            </section>
            <section className="panel" aria-labelledby="events-title"><div className="panel-heading"><h2 id="events-title">행사 일정</h2><a href={link('events')}>전체보기</a></div><div className="empty"><Icon name="calendar" /><p>{updates[1][2]}</p></div></section>
          </div>
          <section className="gallery-section" aria-labelledby="gallery-title"><div className="panel-heading"><h2 id="gallery-title">활동갤러리</h2><a href={link('gallery')}>전체보기</a></div><Gallery /></section>
        </div>
      </> : <>
        <section className="page-banner"><div className="container"><p><a href={link('home')}>홈</a>{group && page ? <> / <a href={link(group[0])}>{group[1]}</a></> : null} / {title}</p><h1>{title}</h1></div></section>
        <div className={group ? 'container page-layout' : 'container page-layout single'}>
          {group && <aside><nav aria-label={group[1] + ' 메뉴'}>{group[2].map(([id, label]) => <a key={id} href={link(id)} aria-current={route === id ? 'page' : undefined}>{label}</a>)}</nav></aside>}
          <article className="page-body">
            {page && <p>{page[2]}</p>}
            {group && !page && <div className="category-links">{group[2].map(([id, name, description]) => <a key={id} href={link(id)}><strong>{name}</strong><span>{description}</span></a>)}</div>}
            {['join', 'login', 'admin', 'contact'].includes(route) && <DemoForm key={route} id={route} title={title} />}
            {route === 'photos' && <Gallery />}
            {route === 'faq' && <div className="faq"><details><summary>회원가입 절차는 어디에서 확인할 수 있나요?</summary><p><a href={link('process')}>가입 절차</a> 페이지에서 확인하실 수 있습니다.</p></details><details><summary>새로운 행사 일정은 어디에 올라오나요?</summary><p><a href={link('events')}>행사 일정</a> 페이지에서 확인하실 수 있습니다.</p></details></div>}
            {route === 'directions' && content.contact.address && <p>{content.contact.address}</p>}
            {!page && !group && <a className="primary" href={link('home')}>홈으로 이동</a>}
          </article>
        </div>
      </>}
    </main>
    <footer><div className="container footer-inner"><div><strong>{content.name}</strong><p>주소 {content.contact.address ?? '공개 준비 중'} <span>·</span> 전화 {content.contact.phone ?? '공개 준비 중'}{content.contact.email ? ' · 이메일 ' + content.contact.email : ''}</p></div><div className="footer-links"><a href={link('privacy')}>개인정보처리방침</a><a href={link('terms')}>이용약관</a><a className="admin" href={link('admin')}><Icon name="lock" /> 관리자</a></div></div></footer>
  </>
}

function Gallery() {
  const images = content.gallery as { file: string; alt: string; caption: string }[]
  return images.length ? <div className="gallery-grid">{images.map(image => <figure key={image.file}><img src={asset(image.file)} alt={image.alt} /><figcaption>{image.caption}</figcaption></figure>)}</div> :
    <div className="gallery-empty"><Icon name="photo" /><p>등록된 활동 사진이 없습니다.</p><a href={link('videos')}>활동 영상 보기</a></div>
}
