import unittest
from service.schemas.city import City
from service.schemas.quiz import Quiz


class MobileSchemaContractTest(unittest.TestCase):
    def test_city_includes_mobile_background_path(self):
        city = City(id=1, name='Тюмень', background='static/cities/tyumen.jpg', description='Город')
        payload = city.model_dump(mode='json')
        self.assertIn('background_path', payload)
        self.assertEqual(payload['background_path'], 'static/cities/tyumen.jpg')
        self.assertEqual(payload['background'], 'static/cities/tyumen.jpg')

    def test_quiz_contains_mobile_questions_answers_and_interests(self):
        quiz = Quiz.model_validate({
            'id': 1, 'name': 'Путешествие', 'questions': [{
                'id': 1, 'question': 'Какой темп?',
                'question_type': {'id': 1, 'type': 'single_to_choose'},
                'answers': [{'id': 1, 'answer': 'Спокойный', 'emoji': None}],
            }],
        })
        payload = quiz.model_dump(mode='json')
        self.assertIn('type', payload['questions'][0])
        self.assertEqual(payload['questions'][0]['type'], 'single_to_choose')
        self.assertEqual(payload['questions'][0]['answer'][0]['text'], 'Спокойный')
        self.assertEqual([x['name'] for x in payload['interests']], [
            'Здоровье', 'Искусство', 'История', 'Культура', 'Набережная',
            'Природа', 'Развлечения', 'Религия', 'Спорт',
        ])
        self.assertTrue(all(isinstance(x['id'], int) and isinstance(x['emoji'], str) for x in payload['interests']))


if __name__ == '__main__':
    unittest.main()

