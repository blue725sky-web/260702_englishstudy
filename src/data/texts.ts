export interface ReadingText {
  id: string
  topic: string
  topicEmoji: string
  english: string
}

export const ALL_TOPICS = ['business', 'travel', 'daily', 'technology', 'health', 'environment']

export const READING_TEXTS: ReadingText[] = [
  {
    id: 'b001',
    topic: 'business',
    topicEmoji: '💼',
    english: `The annual sales meeting was scheduled for Monday morning. All department managers were required to attend and submit their quarterly reports in advance. The finance team had already prepared a comprehensive budget review, highlighting areas where the company could reduce costs and increase revenue. The manager reminded everyone to confirm their attendance by Friday and to send any questions they wanted to discuss during the meeting.`,
  },
  {
    id: 'b002',
    topic: 'business',
    topicEmoji: '💼',
    english: `Our company recently launched a new product line aimed at small business owners. The marketing team developed a campaign to promote the service through social media and email newsletters. Customer feedback from the initial release was mostly positive, though some users requested additional features. The development team is now working to implement those changes before the next version is released.`,
  },
  {
    id: 'b003',
    topic: 'business',
    topicEmoji: '💼',
    english: `The project deadline has been moved to the end of the month. The team leader asked all staff to prioritize their current tasks and avoid scheduling unnecessary meetings. A progress report will be submitted every Thursday so that management can monitor the situation closely. If any issues arise, team members should notify their supervisor immediately rather than waiting for the weekly check-in.`,
  },
  {
    id: 'b004',
    topic: 'business',
    topicEmoji: '💼',
    english: `Following the merger, the two companies will consolidate their headquarters into a single office location. The transition is expected to improve efficiency and reduce operating costs significantly. Employees from both organizations will receive updated contracts and benefit packages by the end of next month. HR is arranging orientation sessions to help new staff members understand the company's policies and culture.`,
  },
  {
    id: 'b005',
    topic: 'business',
    topicEmoji: '💼',
    english: `The board of directors approved the proposal to expand operations into three new markets next year. The strategy involves hiring local staff, establishing partnerships with regional distributors, and adapting the product to meet local regulations. The CEO emphasized that careful planning and coordination between departments would be essential to achieve the company's growth targets on schedule.`,
  },
  {
    id: 't001',
    topic: 'travel',
    topicEmoji: '✈️',
    english: `Traveling abroad for the first time can be both exciting and stressful. It is important to plan your itinerary in advance, book accommodations early, and check the visa requirements for your destination. Keeping copies of important documents such as your passport and travel insurance policy is also highly recommended. Many experienced travelers suggest learning a few basic phrases in the local language to make communication easier.`,
  },
  {
    id: 't002',
    topic: 'travel',
    topicEmoji: '✈️',
    english: `The hotel was conveniently located near the city center, making it easy to reach popular tourist attractions on foot. The staff was professional and helpful, providing detailed recommendations for local restaurants and cultural sites. The rooms were clean and well-equipped, though the air conditioning was not very effective during the summer heat. Overall, the stay was a pleasant experience at a reasonable price.`,
  },
  {
    id: 't003',
    topic: 'travel',
    topicEmoji: '✈️',
    english: `Business travelers often need to balance work responsibilities with the demands of frequent travel. Managing time zones, keeping up with emails, and arranging transportation can be challenging. Many companies now offer travel management services to help employees book flights and hotels efficiently. It is also common for businesses to establish clear expense policies to ensure that travel costs remain within budget.`,
  },
  {
    id: 'd001',
    topic: 'daily',
    topicEmoji: '🌅',
    english: `Maintaining a healthy work-life balance has become increasingly important in modern society. Many people find it difficult to disconnect from work after office hours due to smartphones and remote communication tools. Experts recommend setting clear boundaries, such as turning off work notifications in the evening and taking regular breaks during the day. Spending quality time with family and engaging in hobbies can significantly improve overall well-being.`,
  },
  {
    id: 'd002',
    topic: 'daily',
    topicEmoji: '🌅',
    english: `The local community center announced a series of free workshops designed to help residents develop practical skills. Topics include financial planning, cooking nutritious meals on a budget, and basic computer skills for seniors. Participants are encouraged to register online in advance, as the number of available spots is limited. The center hopes that these programs will strengthen community bonds and support lifelong learning.`,
  },
  {
    id: 'd003',
    topic: 'daily',
    topicEmoji: '🌅',
    english: `Shopping habits have changed dramatically over the past decade. More consumers now prefer to order products online rather than visiting physical stores. Retailers have responded by improving their websites, offering free delivery, and creating easy return policies. However, some shoppers still value the experience of seeing and touching products before purchasing them, which means that traditional stores continue to serve an important role in the retail market.`,
  },
  {
    id: 'tech001',
    topic: 'technology',
    topicEmoji: '💻',
    english: `Artificial intelligence is rapidly transforming many industries, from healthcare to finance and education. Companies are investing heavily in machine learning technologies to automate repetitive tasks, analyze large datasets, and improve decision-making processes. While these developments offer significant benefits, there are growing concerns about job displacement and data privacy. Governments around the world are working to develop regulations that ensure responsible use of AI technology.`,
  },
  {
    id: 'tech002',
    topic: 'technology',
    topicEmoji: '💻',
    english: `The demand for cybersecurity professionals has grown significantly in recent years as organizations face increasingly sophisticated threats. A data breach can result in significant financial losses, reputational damage, and legal consequences. Companies are now required to comply with strict data protection regulations, which include encrypting sensitive information and implementing regular security audits. Training employees to recognize phishing attempts and other social engineering tactics is also considered essential.`,
  },
  {
    id: 'tech003',
    topic: 'technology',
    topicEmoji: '💻',
    english: `Remote work technology has evolved rapidly since many organizations shifted to distributed teams. Video conferencing platforms, cloud storage solutions, and project management tools have become essential components of the modern workplace. Some companies have permanently adopted flexible work arrangements, allowing employees to work from home on a part-time or full-time basis. Studies suggest that remote workers often report higher levels of job satisfaction, though collaboration can be more challenging without regular face-to-face interaction.`,
  },
  {
    id: 'h001',
    topic: 'health',
    topicEmoji: '🏥',
    english: `Regular physical exercise is one of the most effective ways to maintain good health. Research shows that adults who exercise at least thirty minutes per day have a lower risk of developing chronic diseases such as diabetes, heart disease, and certain types of cancer. Exercise also has significant mental health benefits, including reduced stress levels and improved mood. Health professionals recommend incorporating a variety of activities, such as walking, swimming, and strength training, into a weekly routine.`,
  },
  {
    id: 'h002',
    topic: 'health',
    topicEmoji: '🏥',
    english: `A balanced diet plays a crucial role in maintaining physical and mental health. Nutrition experts advise limiting the consumption of processed foods, added sugars, and saturated fats, while increasing the intake of fruits, vegetables, whole grains, and lean proteins. Staying properly hydrated throughout the day is also important. Making small, gradual changes to eating habits is generally more sustainable than following restrictive diets that are difficult to maintain over the long term.`,
  },
  {
    id: 'e001',
    topic: 'environment',
    topicEmoji: '🌿',
    english: `Climate change is one of the most urgent challenges facing the global community today. Rising temperatures are causing more frequent and severe weather events, threatening ecosystems and food supplies around the world. International agreements have been established to encourage countries to reduce greenhouse gas emissions and transition to renewable energy sources. However, progress has been slower than scientists believe is necessary to avoid the most serious consequences of climate change.`,
  },
  {
    id: 'e002',
    topic: 'environment',
    topicEmoji: '🌿',
    english: `Many businesses are now adopting sustainable practices in response to growing consumer demand for environmentally responsible products. These efforts include reducing packaging waste, sourcing materials from certified suppliers, and measuring carbon footprints across the supply chain. Some companies have committed to achieving carbon neutrality within the next decade by investing in renewable energy projects and offsetting remaining emissions through verified carbon credit programs.`,
  },
]

const shownIds = new Set<string>()

export function getNextText(topic = 'all', targetWords?: Set<string>): ReadingText {
  const pool = READING_TEXTS.filter(t => topic === 'all' || t.topic === topic)
  if (pool.length === 0) return READING_TEXTS[0]

  // prefer texts containing target words, unseen first
  const unseen = pool.filter(t => !shownIds.has(t.id))
  const candidates = unseen.length > 0 ? unseen : pool

  if (targetWords && targetWords.size > 0) {
    const withTarget = candidates.filter(t =>
      [...targetWords].some(w => t.english.toLowerCase().includes(w.toLowerCase()))
    )
    if (withTarget.length > 0) {
      const pick = withTarget[Math.floor(Math.random() * withTarget.length)]
      shownIds.add(pick.id)
      if (shownIds.size >= pool.length) shownIds.clear()
      return pick
    }
  }

  const pick = candidates[Math.floor(Math.random() * candidates.length)]
  shownIds.add(pick.id)
  if (shownIds.size >= pool.length) shownIds.clear()
  return pick
}
