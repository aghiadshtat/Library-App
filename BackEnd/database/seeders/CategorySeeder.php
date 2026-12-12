<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['name_ar' => 'برمجة', 'name_en' => 'Programming'],
            ['name_ar' => 'ذكاء اصطناعي', 'name_en' => 'Artificial Intelligence'],
            ['name_ar' => 'تعلم الآلة', 'name_en' => 'Machine Learning'],
            ['name_ar' => 'التعلم العميق', 'name_en' => 'Deep Learning'],
            ['name_ar' => 'علوم الحاسوب', 'name_en' => 'Computer Science'],
            ['name_ar' => 'الشبكات', 'name_en' => 'Networking'],
            ['name_ar' => 'الأمن السيبراني', 'name_en' => 'Cybersecurity'],
            ['name_ar' => 'قواعد البيانات', 'name_en' => 'Databases'],
            ['name_ar' => 'تطوير الويب', 'name_en' => 'Web Development'],
            ['name_ar' => 'تطوير التطبيقات', 'name_en' => 'App Development'],
            ['name_ar' => 'هندسة البرمجيات', 'name_en' => 'Software Engineering'],
            ['name_ar' => 'أنظمة التشغيل', 'name_en' => 'Operating Systems'],
            ['name_ar' => 'الخوارزميات', 'name_en' => 'Algorithms'],
            ['name_ar' => 'الروبوتات', 'name_en' => 'Robotics'],
            ['name_ar' => 'الفيزياء', 'name_en' => 'Physics'],
            ['name_ar' => 'الكيمياء', 'name_en' => 'Chemistry'],
            ['name_ar' => 'الأحياء', 'name_en' => 'Biology'],
            ['name_ar' => 'الرياضيات', 'name_en' => 'Mathematics'],
            ['name_ar' => 'الإحصاء', 'name_en' => 'Statistics'],
            ['name_ar' => 'الفلك', 'name_en' => 'Astronomy'],
            ['name_ar' => 'العلوم البيئية', 'name_en' => 'Environmental Science'],
            ['name_ar' => 'الجيولوجيا', 'name_en' => 'Geology'],
            ['name_ar' => 'الطب', 'name_en' => 'Medicine'],
            ['name_ar' => 'طب الأسنان', 'name_en' => 'Dentistry'],
            ['name_ar' => 'الصيدلة', 'name_en' => 'Pharmacy'],
            ['name_ar' => 'التغذية', 'name_en' => 'Nutrition'],
            ['name_ar' => 'الصحة النفسية', 'name_en' => 'Mental Health'],
            ['name_ar' => 'علم النفس', 'name_en' => 'Psychology'],
            ['name_ar' => 'علم الاجتماع', 'name_en' => 'Sociology'],
            ['name_ar' => 'الفلسفة', 'name_en' => 'Philosophy'],
            ['name_ar' => 'التاريخ', 'name_en' => 'History'],
            ['name_ar' => 'الجغرافيا', 'name_en' => 'Geography'],
            ['name_ar' => 'السياسة', 'name_en' => 'Politics'],
            ['name_ar' => 'الاقتصاد', 'name_en' => 'Economics'],
            ['name_ar' => 'القانون', 'name_en' => 'Law'],
            ['name_ar' => 'إدارة الأعمال', 'name_en' => 'Business Management'],
            ['name_ar' => 'التسويق', 'name_en' => 'Marketing'],
            ['name_ar' => 'المحاسبة', 'name_en' => 'Accounting'],
            ['name_ar' => 'ريادة الأعمال', 'name_en' => 'Entrepreneurship'],
            ['name_ar' => 'التمويل', 'name_en' => 'Finance'],
            ['name_ar' => 'الأدب العربي', 'name_en' => 'Arabic Literature'],
            ['name_ar' => 'الأدب الإنجليزي', 'name_en' => 'English Literature'],
            ['name_ar' => 'الروايات', 'name_en' => 'Novels'],
            ['name_ar' => 'القصص القصيرة', 'name_en' => 'Short Stories'],
            ['name_ar' => 'الشعر', 'name_en' => 'Poetry'],
            ['name_ar' => 'المسرح', 'name_en' => 'Drama'],
            ['name_ar' => 'السير الذاتية', 'name_en' => 'Biographies'],
            ['name_ar' => 'التنمية البشرية', 'name_en' => 'Self Development'],
            ['name_ar' => 'القيادة', 'name_en' => 'Leadership'],
            ['name_ar' => 'التواصل', 'name_en' => 'Communication'],
            ['name_ar' => 'تعلم اللغات', 'name_en' => 'Language Learning'],
            ['name_ar' => 'اللغة العربية', 'name_en' => 'Arabic Language'],
            ['name_ar' => 'اللغة الإنجليزية', 'name_en' => 'English Language'],
            ['name_ar' => 'اللغة الفرنسية', 'name_en' => 'French Language'],
            ['name_ar' => 'اللغة الألمانية', 'name_en' => 'German Language'],
            ['name_ar' => 'اللغة الإسبانية', 'name_en' => 'Spanish Language'],
            ['name_ar' => 'التربية والتعليم', 'name_en' => 'Education'],
            ['name_ar' => 'التعليم المبكر', 'name_en' => 'Early Education'],
            ['name_ar' => 'كتب الأطفال', 'name_en' => 'Children Books'],
            ['name_ar' => 'قصص الأطفال', 'name_en' => 'Children Stories'],
            ['name_ar' => 'الزراعة', 'name_en' => 'Agriculture'],
            ['name_ar' => 'الهندسة المدنية', 'name_en' => 'Civil Engineering'],
            ['name_ar' => 'الهندسة الكهربائية', 'name_en' => 'Electrical Engineering'],
            ['name_ar' => 'الهندسة الميكانيكية', 'name_en' => 'Mechanical Engineering'],
            ['name_ar' => 'الهندسة المعمارية', 'name_en' => 'Architecture'],
            ['name_ar' => 'التصميم', 'name_en' => 'Design'],
            ['name_ar' => 'الفنون', 'name_en' => 'Arts'],
            ['name_ar' => 'الموسيقى', 'name_en' => 'Music'],
            ['name_ar' => 'التصوير', 'name_en' => 'Photography'],
            ['name_ar' => 'الطبخ', 'name_en' => 'Cooking'],
            ['name_ar' => 'الرياضة', 'name_en' => 'Sports'],
            ['name_ar' => 'السفر والسياحة', 'name_en' => 'Travel and Tourism'],
            ['name_ar' => 'الدين', 'name_en' => 'Religion'],
            ['name_ar' => 'الدراسات الإسلامية', 'name_en' => 'Islamic Studies'],
            ['name_ar' => 'الثقافة العامة', 'name_en' => 'General Knowledge'],
            ['name_ar' => 'الغموض', 'name_en' => 'Mystery'],
            ['name_ar' => 'الخيال العلمي', 'name_en' => 'Science Fiction'],
            ['name_ar' => 'الفانتازيا', 'name_en' => 'Fantasy'],
            ['name_ar' => 'الرعب', 'name_en' => 'Horror'],
            ['name_ar' => 'الرومانسية', 'name_en' => 'Romance'],
            ['name_ar' => 'المغامرات', 'name_en' => 'Adventure'],
            ['name_ar' => 'الجريمة والتحقيق', 'name_en' => 'Crime and Mystery'],
        ];

        foreach ($categories as $category) {
            Category::updateOrCreate(
                ['name_en' => $category['name_en']],
                ['name_ar' => $category['name_ar']]
            );
        }
    }
}
