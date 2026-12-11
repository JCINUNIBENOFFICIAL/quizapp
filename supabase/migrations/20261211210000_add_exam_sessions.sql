-- JCIN UNIBEN quiz examination sessions
-- Preserves the original question set and submissions, and seeds the supplied current examination.

create table if not exists public.quiz_exams (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  duration_minutes integer not null default 10 check (duration_minutes > 0),
  is_active boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.quiz_exam_questions (
  id bigserial primary key,
  exam_id uuid not null references public.quiz_exams(id) on delete cascade,
  question text not null,
  options jsonb not null,
  correct_option text not null check (correct_option in ('A','B','C','D')),
  order_index integer not null,
  created_at timestamptz not null default now(),
  unique (exam_id, order_index)
);

alter table public.submissions
  add column if not exists exam_id uuid references public.quiz_exams(id);
alter table public.submissions
  add column if not exists device_id text;

create index if not exists submissions_exam_submitted_at_idx
  on public.submissions(exam_id, submitted_at desc);
create unique index if not exists submissions_one_device_per_exam_idx
  on public.submissions(exam_id, device_id)
  where device_id is not null;

alter table public.quiz_exams enable row level security;
alter table public.quiz_exam_questions enable row level security;
revoke all on public.quiz_exams from anon, authenticated;
revoke all on public.quiz_exam_questions from anon, authenticated;

-- Preserve the original questions as a reusable previous examination.
insert into public.quiz_exams(title, description, duration_minutes, is_active)
select 'Previous Examination — Original Question Set',
       'The original JCIN UNIBEN quiz and its historical submissions.',
       10, false
where not exists (
  select 1 from public.quiz_exams
  where title = 'Previous Examination — Original Question Set'
);

insert into public.quiz_exam_questions(exam_id, question, options, correct_option, order_index)
select e.id, q.question, q.options, q.correct_option, q.id::integer
from public.quiz_exams e
cross join public.questions q
where e.title = 'Previous Examination — Original Question Set'
on conflict (exam_id, order_index) do nothing;

update public.submissions s
set exam_id = e.id
from public.quiz_exams e
where e.title = 'Previous Examination — Original Question Set'
  and s.exam_id is null;

-- Seed the exact current 40-question set without changing its wording or answer keys.
insert into public.quiz_exams(title, description, duration_minutes, is_active)
select 'JCIN UNIBEN Knowledge Quiz — Current Examination',
       'Current examination using the 40 questions supplied for this sitting. Previous question sets and submissions are retained.',
       10, true
where not exists (
  select 1 from public.quiz_exams
  where title = 'JCIN UNIBEN Knowledge Quiz — Current Examination'
);

update public.quiz_exams
set is_active = (title = 'JCIN UNIBEN Knowledge Quiz — Current Examination')
where title in (
  'Previous Examination — Original Question Set',
  'JCIN UNIBEN Knowledge Quiz — Current Examination'
);

insert into public.quiz_exam_questions(exam_id, question, options, correct_option, order_index)
select e.id, q.question, q.options, q.correct_option, q.order_index
from public.quiz_exams e
cross join jsonb_to_recordset($seed$
[
  {
    "order_index": 1,
    "question": "JCI stands for:",
    "options": {
      "A": "Junior Community International",
      "B": "Junior Chamber International",
      "C": "Junior Chambers International",
      "D": "Joint Chamber International"
    },
    "correct_option": "B"
  },
  {
    "order_index": 2,
    "question": "According to the leadership training, you don't need the highest office to:",
    "options": {
      "A": "Gain authority over members.",
      "B": "Demonstrate leadership.",
      "C": "Become the Local President.",
      "D": "Receive awards."
    },
    "correct_option": "B"
  },
  {
    "order_index": 3,
    "question": "Before a motion can be debated during a meeting, it must first be:",
    "options": {
      "A": "Be voted upon.",
      "B": "Be moved and seconded.",
      "C": "Be approved by the Secretary.",
      "D": "Be signed by the President."
    },
    "correct_option": "B"
  },
  {
    "order_index": 4,
    "question": "The founder who organised the first group of 32 young men was:",
    "options": {
      "A": "C. William Brownfield",
      "B": "Henry Giessenbier Jr.",
      "C": "Otunba Bola Adewumi",
      "D": "Pascal Dike"
    },
    "correct_option": "B"
  },
  {
    "order_index": 5,
    "question": "Which of the following is NOT one of the JCI Areas of Opportunity?",
    "options": {
      "A": "Individual Development",
      "B": "Community Impact",
      "C": "Business & Entrepreneurship",
      "D": "Political Development"
    },
    "correct_option": "D"
  },
  {
    "order_index": 6,
    "question": "The officer responsible for presiding over an official meeting is the:",
    "options": {
      "A": "Local Organisation Treasurer",
      "B": "Local Organisation President or Presiding Officer",
      "C": "Committee Chairman",
      "D": "Project Director"
    },
    "correct_option": "B"
  },
  {
    "order_index": 7,
    "question": "Which statement best reflects the JCI leadership philosophy?",
    "options": {
      "A": "Leadership belongs only to elected executives.",
      "B": "Leadership is determined by seniority.",
      "C": "Leadership is about influence and service, not merely position.",
      "D": "Leadership begins after assuming office."
    },
    "correct_option": "C"
  },
  {
    "order_index": 8,
    "question": "The JCI Creed was officially adopted in:",
    "options": {
      "A": "1946",
      "B": "1947",
      "C": "1948",
      "D": "1952"
    },
    "correct_option": "C"
  },
  {
    "order_index": 9,
    "question": "The official dress code for a regular JCI meeting is generally:",
    "options": {
      "A": "Smart Casual",
      "B": "Corporate/Formal",
      "C": "Sports Wear",
      "D": "Traditional Wear"
    },
    "correct_option": "B"
  },
  {
    "order_index": 10,
    "question": "Who became the first Nigerian to serve as JCI World President?",
    "options": {
      "A": "Otunba Bola Adewumi",
      "B": "Tony Abolo",
      "C": "Pascal Dike",
      "D": "Anthony Iyogioje"
    },
    "correct_option": "C"
  },
  {
    "order_index": 11,
    "question": "Which of the following correctly lists the four Areas of Opportunity?",
    "options": {
      "A": "Individual Development, Community Impact, Business & Entrepreneurship, International Cooperation",
      "B": "Individual Development, Leadership, Community Impact, Fellowship",
      "C": "Business Development, Politics, Community Service, International Relations",
      "D": "Individual Development, Sports, Business & Entrepreneurship, International Cooperation"
    },
    "correct_option": "A"
  },
  {
    "order_index": 12,
    "question": "A Point of Order is raised when:",
    "options": {
      "A": "A member wants to introduce a new motion.",
      "B": "A member believes the rules of procedure are being violated.",
      "C": "A member wants to end the meeting.",
      "D": "A member wishes to congratulate the Chair."
    },
    "correct_option": "B"
  },
  {
    "order_index": 13,
    "question": "Which of the following best represents proper JCI dressing etiquette?",
    "options": {
      "A": "Wearing the most expensive clothes.",
      "B": "Dressing neatly, cleanly and professionally.",
      "C": "Dressing according to fashion trends.",
      "D": "Wearing casual clothing to every meeting."
    },
    "correct_option": "B"
  },
  {
    "order_index": 14,
    "question": "The organisation founded in 1915 was originally known as:",
    "options": {
      "A": "Junior Chamber International",
      "B": "Young Men's Progressive Civic Association (YMPCA)",
      "C": "Junior Chamber of Commerce",
      "D": "United States Junior Chamber"
    },
    "correct_option": "B"
  },
  {
    "order_index": 15,
    "question": "How many Areas of Opportunity are there in JCI?",
    "options": {
      "A": "Two",
      "B": "Three",
      "C": "Four",
      "D": "Five"
    },
    "correct_option": "C"
  },
  {
    "order_index": 16,
    "question": "One of the recurring messages in the leadership session was:",
    "options": {
      "A": "Wait for opportunities to come to you.",
      "B": "Lead • Serve • Create Impact.",
      "C": "Position comes before service.",
      "D": "Leadership is only for executives."
    },
    "correct_option": "B"
  },
  {
    "order_index": 17,
    "question": "Which motion is commonly used to formally end a meeting?",
    "options": {
      "A": "Motion to Suspend",
      "B": "Motion to Adjourn",
      "C": "Motion to Amend",
      "D": "Motion to Reconsider"
    },
    "correct_option": "B"
  },
  {
    "order_index": 18,
    "question": "Which of the following best describes the type of leadership JCI encourages among its members?",
    "options": {
      "A": "Leadership that depends mainly on holding official positions.",
      "B": "Leadership that focuses on service, responsibility and creating positive impact.",
      "C": "Leadership that is limited to elected executive members.",
      "D": "Leadership that prioritises personal recognition above teamwork."
    },
    "correct_option": "B"
  },
  {
    "order_index": 19,
    "question": "Proper dressing and etiquette help to:",
    "options": {
      "A": "Promote the image and values of JCI.",
      "B": "Reduce the duration of meetings.",
      "C": "Guarantee election into office.",
      "D": "Increase membership dues."
    },
    "correct_option": "A"
  },
  {
    "order_index": 20,
    "question": "The four Areas of Opportunity were designed to help members:",
    "options": {
      "A": "Compete for leadership positions.",
      "B": "Achieve balanced personal and organisational development.",
      "C": "Increase membership dues.",
      "D": "Prepare only for business."
    },
    "correct_option": "B"
  },
  {
    "order_index": 21,
    "question": "Which of the following was highlighted as a practical way to develop leadership in JCIN UNIBEN?",
    "options": {
      "A": "Waiting until elected into office.",
      "B": "Joining a Directorate, Committee and Family.",
      "C": "Attending meetings without participating.",
      "D": "Contesting for office immediately after induction."
    },
    "correct_option": "B"
  },
  {
    "order_index": 22,
    "question": "JCI was introduced to Nigeria through the efforts of:",
    "options": {
      "A": "Tony Abolo",
      "B": "Kunbi Wuraola",
      "C": "Otunba Bola Adewumi",
      "D": "Pascal Dike"
    },
    "correct_option": "C"
  },
  {
    "order_index": 23,
    "question": "Parliamentary Procedure is primarily intended to:",
    "options": {
      "A": "Prevent members from debating.",
      "B": "Protect the rights of both the majority and the minority.",
      "C": "Give absolute authority to the Chair.",
      "D": "Reduce the number of motions."
    },
    "correct_option": "B"
  },
  {
    "order_index": 24,
    "question": "Which statement about JCIN UNIBEN is correct?",
    "options": {
      "A": "It is Nigeria's first Local Organisation.",
      "B": "It is a Collegiate Chapter under JCI Nigeria.",
      "C": "It functions independently of JCI Nigeria.",
      "D": "It is a National Organisation."
    },
    "correct_option": "B"
  },
  {
    "order_index": 25,
    "question": "Which Area of Opportunity focuses on developing members' leadership knowledge, skills and character?",
    "options": {
      "A": "Community Impact",
      "B": "Business & Entrepreneurship",
      "C": "Individual Development",
      "D": "International Cooperation"
    },
    "correct_option": "C"
  },
  {
    "order_index": 26,
    "question": "During an official JCI meeting, which of the following is considered inappropriate?",
    "options": {
      "A": "Wearing polished shoes.",
      "B": "Wearing corporate attire.",
      "C": "Wearing bathroom slippers.",
      "D": "Wearing an identification tag."
    },
    "correct_option": "C"
  },
  {
    "order_index": 27,
    "question": "Which statement best completes the phrase: \"Leadership is not just about the position you hold, but...\"?",
    "options": {
      "A": "the recognition you receive.",
      "B": "the difference you make.",
      "C": "the office you occupy.",
      "D": "the authority you possess."
    },
    "correct_option": "B"
  },
  {
    "order_index": 28,
    "question": "JCI became an international organisation after the:",
    "options": {
      "A": "First National Convention in the United States.",
      "B": "Inter-American Congress held in Mexico City in 1944.",
      "C": "Establishment of JCI Lagos Metropolitan.",
      "D": "Adoption of the JCI Creed."
    },
    "correct_option": "B"
  },
  {
    "order_index": 29,
    "question": "A Point of Information is raised when a member wishes to:",
    "options": {
      "A": "Challenge the Chair's ruling.",
      "B": "Obtain clarification on the matter under discussion.",
      "C": "Adjourn the meeting.",
      "D": "Introduce a new motion."
    },
    "correct_option": "B"
  },
  {
    "order_index": 30,
    "question": "Which of the following correctly matches the event with its year?",
    "options": {
      "A": "JCI introduced to Nigeria — 1957",
      "B": "JCI Creed adopted — 1946",
      "C": "Junior Chamber of Commerce — 1920",
      "D": "JCI Senate established — 1948"
    },
    "correct_option": "A"
  },
  {
    "order_index": 31,
    "question": "Which of the following is NOT a characteristic of effective leadership?",
    "options": {
      "A": "Integrity",
      "B": "Accountability",
      "C": "Self-centredness",
      "D": "Responsibility"
    },
    "correct_option": "C"
  },
  {
    "order_index": 32,
    "question": "Members who violate the approved dress code may be disciplined according to the:",
    "options": {
      "A": "JCI Mission.",
      "B": "Local Organisation's Constitution and Standing Rules.",
      "C": "JCI Vision.",
      "D": "Decision of the Project Chairman."
    },
    "correct_option": "B"
  },
  {
    "order_index": 33,
    "question": "Which Area of Opportunity promotes enterprise, innovation and economic empowerment?",
    "options": {
      "A": "Individual Development",
      "B": "Community Impact",
      "C": "Business & Entrepreneurship",
      "D": "International Cooperation"
    },
    "correct_option": "C"
  },
  {
    "order_index": 34,
    "question": "The JCI Mission is to:",
    "options": {
      "A": "Build the world's largest youth network.",
      "B": "Provide leadership development opportunities that empower young people to create positive change.",
      "C": "Promote business and entrepreneurship only.",
      "D": "Develop future politicians."
    },
    "correct_option": "B"
  },
  {
    "order_index": 35,
    "question": "A motion cannot be debated until it has been:",
    "options": {
      "A": "Written into the Constitution.",
      "B": "Moved and seconded.",
      "C": "Approved by the Secretary.",
      "D": "Signed by the President."
    },
    "correct_option": "B"
  },
  {
    "order_index": 36,
    "question": "Which of the following best reflects proper meeting etiquette?",
    "options": {
      "A": "Interrupting speakers when necessary.",
      "B": "Speaking without recognition from the Chair.",
      "C": "Respecting the Chair and observing meeting procedures.",
      "D": "Leaving the meeting without permission."
    },
    "correct_option": "C"
  },
  {
    "order_index": 37,
    "question": "The JCI Vision is to be:",
    "options": {
      "A": "The largest youth organisation in the world.",
      "B": "The foremost global network of young leaders.",
      "C": "The leading business organisation in Africa.",
      "D": "The world's biggest volunteer association."
    },
    "correct_option": "B"
  },
  {
    "order_index": 38,
    "question": "Which Area of Opportunity encourages collaboration with members from other National Organisations?",
    "options": {
      "A": "Community Impact",
      "B": "Business & Entrepreneurship",
      "C": "International Cooperation",
      "D": "Individual Development"
    },
    "correct_option": "C"
  },
  {
    "order_index": 39,
    "question": "According to the leadership training, JCI prepares members for leadership mainly through:",
    "options": {
      "A": "Classroom lectures only.",
      "B": "Practical experience, teamwork and project execution.",
      "C": "Written examinations only.",
      "D": "Leadership titles."
    },
    "correct_option": "B"
  },
  {
    "order_index": 40,
    "question": "Which of the following projects best represents Community Impact?",
    "options": {
      "A": "A free medical outreach for a host community.",
      "B": "A directors' planning meeting.",
      "C": "A members-only public speaking class.",
      "D": "An executive council retreat."
    },
    "correct_option": "A"
  }
] 
$seed$::jsonb) as q(
  order_index integer,
  question text,
  options jsonb,
  correct_option text
)
where e.title = 'JCIN UNIBEN Knowledge Quiz — Current Examination'
on conflict (exam_id, order_index) do nothing;
