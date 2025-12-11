//
//  RMLessonPart.swift
//  IKara
//
//  Created by admin on 12/11/25.
//

import RealmSwift

class RMLessonPart: Object {
	@Persisted(primaryKey: true)
	var id: ObjectId

	@Persisted var title = ""
	@Persisted var lessons: List<RMLesson>
}

class RMLesson: Object {
	@Persisted(primaryKey: true)
	var id: ObjectId

	@Persisted var title = ""
	@Persisted var questions: List<RMQuestion>
	@Persisted var score: Int = 0
	@Persisted var progress: Double = 0.0

	@Persisted(originProperty: "lessons")
	var lessonPart: LinkingObjects<RMLessonPart>
}

class RMQuestion: Object {
	@Persisted(primaryKey: true)
	var id: ObjectId

	@Persisted var question = ""
	@Persisted var options: List<String>
	@Persisted var correctAnswer = ""

	// FIX: phải trỏ về RMLesson vì "questions" nằm trong RMLesson
	@Persisted(originProperty: "questions")
	var lesson: LinkingObjects<RMLesson>
}
