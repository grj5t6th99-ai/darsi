import html
STYLE='''<style>
:root{color-scheme:light dark;--bg:light-dark(#fff,#150b10);--ink:light-dark(#1f1418,#f5eef1);--mut:light-dark(#6d5a62,#b8a6ad);--m:#8a1538;--mi:light-dark(#8a1538,#ec8aa6);--line:light-dark(#ecdfe4,#36232c)}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.65 "Readex Pro",system-ui,sans-serif}
header{background:#8a1538;color:#fff;padding:28px 24px}header a{color:#fff;text-decoration:none;font-weight:700;font-size:28px}header p{margin:4px 0 0;opacity:.8}
main{max-width:760px;margin:0 auto;padding:32px 24px 64px}h1{font-size:32px;margin:0 0 4px;text-wrap:balance}h2{font-size:20px;margin:32px 0 8px;color:var(--mi)}
.upd{color:var(--mut);margin:0 0 24px}a{color:var(--mi)}li{margin:4px 0}table{border-collapse:collapse;width:100%;margin:8px 0}td,th{border:1px solid var(--line);padding:8px 10px;text-align:left;vertical-align:top}th{background:light-dark(#faf5f7,#1f1218)}
footer{border-top:1px solid var(--line);color:var(--mut);font-size:14px;padding:20px 24px;text-align:center}
</style>'''
def page(title,body):
    return f'''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{title} - Darsi</title>
<link href="https://fonts.googleapis.com/css2?family=Readex+Pro:wght@400;600;700&display=swap" rel="stylesheet">{STYLE}</head><body>
<header><a href="./">Darsi</a><p>Lesson packs for teachers · by Unity Facilities Management &amp; Services WLL</p></header>
<main><h1>{title}</h1><p class="upd">Last updated 21 December 2026</p>{body}</main>
<footer><a href="./">Back to Darsi</a> · <a href="privacy.html">Privacy policy</a> · <a href="terms.html">Terms of use</a> · <a href="mailto:hello@unityfacilities.qa">hello@unityfacilities.qa</a></footer></body></html>'''

privacy='''
<p>Darsi is a lesson pack builder for teachers, run by Unity Facilities Management &amp; Services WLL, Doha, Qatar ("we", "us"). This policy explains what we collect when you use Darsi at darsi.unityfacilities.qa, why, and the choices you have.</p>
<h2>What we collect</h2>
<table><tr><th>Information</th><th>Why we need it</th></tr>
<tr><td>Your name, email address and password (stored encrypted)</td><td>To create your account and sign you in</td></tr>
<tr><td>Mobile number, country and school</td><td>To contact you about payments and support, and to use your school's lesson plan template and your country's curriculum</td></tr>
<tr><td>Your teaching profile: subjects, textbooks, grades, lesson length, language and curriculum</td><td>To fill your lesson plans automatically</td></tr>
<tr><td>Lessons you upload or paste, and the lesson packs Darsi makes from them</td><td>To make your lesson pack and keep it in My lessons</td></tr>
<tr><td>Your school's lesson plan template, if you upload one</td><td>To format lesson plans for every teacher at that school</td></tr>
<tr><td>Payment requests and the payment slips you upload</td><td>To check your payment and activate your plan</td></tr>
<tr><td>Usage records: when you generate content, which part, and how many requests</td><td>To apply the free trial and fair-use limits, and to keep the service running well</td></tr>
<tr><td>Feedback you send us</td><td>To fix problems and improve Darsi</td></tr></table>
<p>We do not collect card numbers. Payments are made by Fawran or bank transfer outside Darsi.</p>
<h2>Students' information</h2>
<p>Darsi is for teachers. Please do not upload students' names, photos, grades or other personal details. Lessons and textbook pages are all Darsi needs.</p>
<h2>Who processes your information</h2>
<p>We use a small number of service providers to run Darsi. They process information only to provide their service to us:</p>
<ul><li><b>Supabase</b>: accounts, database and file storage.</li>
<li><b>Anthropic</b>: the AI that writes lesson plans, worksheets, slides, identity activities and games. The lesson text and any photos you upload are sent to it to produce your pack.</li>
<li><b>GitHub Pages</b>: hosts the Darsi website.</li>
<li><b>Wikimedia Commons</b>: the free photo library searched when you add real photos to slides. Only the search words are sent, never your personal details.</li>
<li><b>Our email provider</b>: sends sign-up, password and account emails from hello@unityfacilities.qa.</li></ul>
<p>These providers may store information outside Qatar. We do not sell your information or use it for advertising.</p>
<h2>Who can see your information</h2>
<ul><li>Your lessons and lesson packs are private to you.</li>
<li>Your school's template is shared with other teachers who choose the same school, so their plans use it too.</li>
<li>Darsi administrators at Unity Facilities can see account details, payment requests and slips, and usage totals, to manage subscriptions and support.</li></ul>
<h2>How long we keep it</h2>
<p>We keep your account and lessons while your account is open. Payment records are kept as long as accounting law requires. If you ask us to delete your account, we delete your profile, lessons and uploaded files within 30 days, except records we must keep by law.</p>
<h2>Your choices and rights</h2>
<p>You can update your profile at any time in My profile, and delete lessons in My lessons. To get a copy of your information, correct it, or delete your account, email <a href="mailto:hello@unityfacilities.qa">hello@unityfacilities.qa</a> from your account email. We handle personal information in line with Qatar's Law No. 13 of 2016 on Personal Data Privacy Protection and the laws of the country you teach in.</p>
<h2>Browser storage</h2>
<p>Darsi keeps you signed in and remembers your recent settings using your browser's storage. We do not use advertising or tracking cookies.</p>
<h2>Security</h2>
<p>Your information is sent over encrypted connections, and each teacher can only reach their own records. No online service is perfectly secure, so please use a strong password that you do not use elsewhere.</p>
<h2>Changes</h2>
<p>If we change this policy, we will update the date above and tell you in Darsi when the change is important.</p>
<h2>Contact</h2>
<p>Unity Facilities Management &amp; Services WLL, Doha, Qatar · <a href="mailto:hello@unityfacilities.qa">hello@unityfacilities.qa</a></p>'''

terms='''
<p>These terms apply when you use Darsi, a lesson pack builder run by Unity Facilities Management &amp; Services WLL, Doha, Qatar ("we", "us"). By creating an account you agree to them.</p>
<h2>1. Your account</h2>
<ul><li>Darsi is for teachers and school staff. Give accurate details, including your name, school and mobile number.</li>
<li>Each account is for one teacher. Do not share your sign-in with others.</li>
<li>Keep your password safe. You are responsible for what happens in your account.</li></ul>
<h2>2. Free trial and plans</h2>
<p>Every new account includes one free lesson pack. After that, a plan is needed:</p>
<table><tr><th>Plan</th><th>Price</th><th>Total</th></tr>
<tr><td>3 months</td><td>QAR 75 per month</td><td>QAR 225</td></tr>
<tr><td>6 months</td><td>QAR 70 per month</td><td>QAR 420</td></tr>
<tr><td>12 months</td><td>QAR 65 per month</td><td>QAR 780</td></tr></table>
<ul><li>Pay the total by Fawran or bank transfer using the details on the My plan page, and include your reference code.</li>
<li>Upload the payment slip in Darsi or email it to hello@unityfacilities.qa. We activate your plan once we have confirmed the payment, usually within one working day.</li>
<li>A plan runs from the day it is activated. Renewing early adds the new months after your current plan ends.</li>
<li>Plans do not renew automatically. Nothing is charged without you making a new payment.</li>
<li>Prices may change. A change never affects a plan you have already paid for.</li></ul>
<h2>3. Refunds</h2>
<p>Once a plan is activated it cannot be refunded, except where the law requires it. If Darsi is unavailable for a long period because of a fault on our side, contact us and we will extend your plan fairly. If you paid by mistake, or paid twice, email us within 14 days and we will refund the extra amount.</p>
<h2>4. Fair use</h2>
<p>Plans are for one teacher's own lessons. To keep Darsi fast for everyone, there is a daily limit on how much each account can generate. Normal classroom use stays well within it. Automated or bulk use, or reselling Darsi's output as a service, is not allowed.</p>
<h2>5. Your content</h2>
<ul><li>You keep the rights to the lessons and templates you upload. You confirm you are allowed to use them, for example as material your school has given you.</li>
<li>You may use, edit and share the lesson packs Darsi makes for your teaching and your school.</li>
<li>Do not upload students' personal information, or anything unlawful or offensive.</li></ul>
<h2>6. Check what the AI writes</h2>
<p>Darsi uses artificial intelligence. It works hard to be accurate, but it can make mistakes, including in facts, religious content, translations and answers. Always review a lesson pack before using it with students. You and your school stay responsible for what is taught.</p>
<h2>7. Photos</h2>
<p>Real photos come from Wikimedia Commons, and each slide shows the photo's credit. Keep the credit when you share slides. Photos you upload yourself must be ones you are allowed to use.</p>
<h2>8. Availability and changes</h2>
<p>We aim to keep Darsi available and improving, but we cannot promise it will always be uninterrupted or free of errors. We may add, change or remove features.</p>
<h2>9. Ending your account</h2>
<p>You can stop using Darsi at any time and ask us to delete your account. We may suspend an account that breaks these terms, for example through account sharing, misuse or non-payment, and we will tell you why.</p>
<h2>10. Liability</h2>
<p>As far as the law allows, we are not liable for indirect losses, and our total liability to you is limited to the amount you paid for your current plan.</p>
<h2>11. Law</h2>
<p>These terms are governed by the laws of the State of Qatar, and the courts of Qatar handle any dispute. Teachers outside Qatar keep any rights the laws of their own country give them.</p>
<h2>12. Contact</h2>
<p>Questions about these terms: <a href="mailto:hello@unityfacilities.qa">hello@unityfacilities.qa</a>. See also our <a href="privacy.html">privacy policy</a>.</p>'''


import re
EMAIL='hello@viibe.store'
def lk(t):
    t=t.replace('Unity Facilities Management &amp; Services WLL, Doha, Qatar','viibe.store, Sri Lanka')
    t=t.replace('Darsi is a lesson pack builder for teachers','Paadam is a lesson pack builder for teachers')
    t=t.replace('darsi.unityfacilities.qa','teach.viibe.store').replace('Darsi','Paadam')
    t=t.replace('hello@unityfacilities.qa',EMAIL)
    t=t.replace("We handle personal information in line with Qatar's Law No. 13 of 2016 on Personal Data Privacy Protection and the laws of the country you teach in.","We handle personal information in line with Sri Lanka's Personal Data Protection Act, No. 9 of 2022.")
    t=t.replace('These providers may store information outside Qatar.','These providers may store information outside Sri Lanka.')
    t=t.replace('To use your school\'s lesson plan template and your country\'s curriculum','To use your school\'s lesson plan template and the right curriculum')
    t=t.replace('identity activities','Sri Lankan identity activities')
    t=re.sub(r'<table><tr><th>Plan</th><th>Price</th><th>Total</th></tr>.*?</table>','<table><tr><th>Plan</th><th>Price</th></tr><tr><td>3 months</td><td>LKR 1,000</td></tr><tr><td>6 months</td><td>LKR 1,500</td></tr><tr><td>12 months</td><td>LKR 2,000</td></tr></table>',t,flags=re.S)
    t=t.replace('Pay the total by Fawran or bank transfer using the details on the My plan page, and include your reference code.','Pay the plan price by bank transfer (or LankaQR, where offered) using the details on the My plan page, and include your reference code.')
    t=t.replace('Payments are made by Fawran or bank transfer outside Darsi.','Payments are made by bank transfer or LankaQR outside Paadam.').replace('Payments are made by Fawran or bank transfer outside Paadam.','Payments are made by bank transfer or LankaQR outside Paadam.')
    t=t.replace('These terms are governed by the laws of the State of Qatar, and the courts of Qatar handle any dispute. Teachers outside Qatar keep any rights the laws of their own country give them.','These terms are governed by the laws of the Democratic Socialist Republic of Sri Lanka, and the courts of Sri Lanka handle any dispute.')
    t=t.replace('privacy.html','privacy-lk.html').replace('terms.html','terms-lk.html')
    return t
pg=lambda title,body:lk(page(title,body)).replace('Lessons packs','Lesson packs').replace('by Unity Facilities Management &amp; Services WLL','by viibe.store')
open('/home/claude/darsi/privacy-lk.html','w').write(pg('Privacy policy',privacy))
open('/home/claude/darsi/terms-lk.html','w').write(pg('Terms of use',terms))
