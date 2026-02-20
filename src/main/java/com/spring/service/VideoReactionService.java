package com.spring.service;

/**
 * Video like/dislike reactions.
 * reaction = true  => like
 * reaction = false => dislike
 */
public interface VideoReactionService {

    long countLikes(int videoId);

    long countDislikes(int videoId);

    /**
     * @return Boolean.TRUE for like, Boolean.FALSE for dislike, null if no reaction.
     */
    Boolean getUserReaction(int userId, int videoId);

    /**
     * Toggle a reaction:
     * - If user has the same reaction already, remove it.
     * - If user has opposite reaction, update it.
     * - If user has no reaction, create it.
     *
     * @param reaction true=like, false=dislike
     */
    ReactionResult toggleReaction(int userId, int videoId, boolean reaction);

    class ReactionResult {
        public long likeCount;
        public long dislikeCount;
        public String myReaction; // "like", "dislike", "none"

        public ReactionResult(long likeCount, long dislikeCount, String myReaction) {
            this.likeCount = likeCount;
            this.dislikeCount = dislikeCount;
            this.myReaction = myReaction;
        }
    }
}
