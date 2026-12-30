<?php

// Only what differs from Laravel's own English texts.
return [
    'attributes' => [
        // "The term of card 31 field is required", not "flashcards.30.term".
        'flashcards.*.term'       => 'term of card :position',
        'flashcards.*.definition' => 'definition of card :position',
        'flashcards.*.image_path' => 'picture of card :position',
        'topics.*'                => 'topic',
        'images.*'                => 'photo',
    ],
];
