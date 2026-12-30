-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_charge__aura03.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = A.ScaleAttr[2]
			r8 = (r4 + r5)
			r9 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r12 = floor(r10)
			r10 = (r12 < 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r14 = (0.0 - r13)
			r13 = (r14 + r12)
			r14 = (r5 * 2.0)
			r12 = fma(r10, (-0.53191502178454653), 1.0900000333786011)
			r15 = floor(r14)
			r14 = fma(r10, (-0.53191502178454653), 1.0900000333786011)
			r16 = (r3 + (-0.4699999988079071))
			r17 = fma(r10, (-0.53191502178454653), 1.0900000333786011)
			r10 = (r2 * 2.0)
			r18 = (r9 * 0)
			r9 = floor(r10)
			r10 = (r8 * 0)
			r8 = fma((-0.94871784682967109), r16, 0.8399999737739563)
			r19 = (r3 + (-0.86000001430511475))
			r20 = fma((-0.94871784682967109), r16, 0.8399999737739563)
			r21 = fma((-0.94871784682967109), r16, 0.8399999737739563)
			r16 = (r11 * 0)
			r11 = fma(r19, (-3.3571431916587549), 0.4699999988079071)
			r22 = fma(r19, (-3.3571431916587549), 0.4699999988079071)
			r23 = fma(r19, (-3.3571431916587549), 0.4699999988079071)
			r19 = fma(r18, 2.0, 0)
			r18 = fma(r16, 2.0, 0)
			r16 = fma(r10, 2.0, 0)
			r10 = (r9 < 0.0)
			r24 = (r10 and 1.0 or 0.0)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 0)
			r25 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r24)
			r24 = (r10 + r9)
			r9 = (r3 >= 0.4699999988079071)
			r10 = (r9 and 1.0 or 0.0)
			r9 = fma(r25, (-1.0900000333786011), 1.0900000333786011)
			r26 = (0.0 - r10)
			r27 = fma(r25, r26, r25)
			r26 = fma(r25, (-1.0900000333786011), 1.0900000333786011)
			r28 = fma(r25, (-1.0900000333786011), 1.0900000333786011)
			r25 = (r15 < 0.0)
			r29 = (r25 and 1.0 or 0.0)
			r25 = (r24 * 0)
			r24 = (r15 > 0.0)
			r15 = (r24 and 1.0 or 0.0)
			r24 = fma(r12, r27, r9)
			r12 = fma(r17, r27, r26)
			r17 = fma(r14, r27, r28)
			r28 = (r3 >= 0.86000001430511475)
			r27 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r29)
			r29 = (r28 + r15)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r27)
			r28 = fma(r10, r15, r10)
			r10 = (r29 * 0)
			r29 = fma(r20, r28, r17)
			r17 = (r13 * 0)
			r13 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r14 = (0.0 - r3)
			r26 = fma(r27, r14, r27)
			r14 = fma(r21, r28, r12)
			r21 = fma(r8, r28, r24)
			r24 = fma(r23, r26, r14)
			r14 = (r18 * r10)
			r23 = fma(r22, r26, r29)
			r22 = (r10 * r13)
			r10 = fma(r14, (-2.0), r18)
			r18 = fma(r11, r26, r21)
			r26 = (r19 * r17)
			r11 = (r16 * r25)
			r21 = (r25 * r20)
			r25 = (r17 * r15)
			r17 = fma(r26, (-2.0), r19)
			r26 = fma(r11, (-2.0), r16)
			r16 = (r1 + D[2][4])
			r11 = fma(r22, (-2.0), r13)
			r13 = fma(r21, (-2.0), r20)
			r20 = fma(r25, (-2.0), r15)
			r15 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = (r16 * (-0.074000599547213899))
			r19 = exp2(r22)
			r22 = fma((-19.495720694526682), r19, 19.495720694526682)
			r19 = (0.0 - r22)
			r22 = (r16 + r19)
			r19 = (r22 * 19.999995231629555)
			r22 = (r19 * 0)
			r19 = (r22 * 0)
			r14 = (r22 * (-1))
			r29 = (r22 * 0)
			r22 = (r16 * (-0.074000599547213899))
			r16 = exp2(r22)
			r22 = fma(r16, (-19.999995231629555), 19.999995231629555)
			r16 = fma(r3, 0, r18)
			r18 = A.ScaleAttr[4]
			r8 = fma(r3, 0, r23)
			r23 = fma(r3, 0, r24)
			r24 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r12 = fma(r22, r15, r19)
			r15 = A.ScaleAttr[3]
			r19 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r6 * r16)
			r16 = fma(r19, 0, r11)
			r19 = fma(r4, 0, r20)
			r20 = fma(r2, 6.2831854820251465, r13)
			r13 = (r8 * r7)
			r8 = fma(r22, r25, r14)
			r25 = fma(r22, r21, r29)
			r29 = fma(r17, r1, r19)
			r17 = fma(r10, r1, r16)
			r10 = fma(r26, r1, r20)
			r20 = fma(r12, r18, r24)
			r12 = fma(r8, r18, r3)
			r8 = fma(r25, r18, r28)
			r28 = (r23 * r15)
			K[22] = (r5 * D[3][2])
			K[21] = (r13 * D[3][3])
			K[23] = (r28 * D[3][4])
			r28 = (r20 * D[4][1])
			r13 = sin(r10)
			r5 = cos(r10)
			r10 = cos(r29)
			r23 = sin(r17)
			r15 = (r20 * D[6][1])
			r18 = (r20 * D[5][1])
			r20 = fma(r12, D[6][2], r15)
			r15 = cos(r17)
			r17 = fma(r12, D[4][2], r28)
			r28 = fma(r12, D[5][2], r18)
			r12 = sin(r29)
			K[18] = (r10 * r23)
			r29 = (r23 * r5)
			r18 = (r23 * r13)
			K[17] = (r10 * r13)
			r23 = fma(r8, D[6][3], r20)
			r20 = fma(r8, D[4][3], r17)
			r17 = fma(r8, D[5][3], r28)
			r8 = (r15 * r13)
			r13 = (r15 * r5)
			K[16] = (r10 * r15)
			K[15] = (r10 * r5)
			r10 = (0.0 - r29)
			K[14] = fma(r12, r8, r10)
			r10 = (0.0 - r8)
			K[13] = fma(r12, r29, r10)
			K[20] = fma(r12, r13, r18)
			K[11] = (0.0 - r12)
			K[8] = fma(r12, r18, r13)
			K[12] = (r20 + D[4][4])
			K[9] = (r17 + D[5][4])
			r17 = (K[12] * W[11][1])
			r20 = (K[12] * W[10][1])
			K[7] = (r23 + D[6][4])
			r23 = fma(K[9], W[11][2], r17)
			r17 = fma(K[9], W[10][2], r20)
			r20 = fma(K[7], W[11][3], r23)
			r23 = fma(K[7], W[10][3], r17)
			r17 = (r20 + W[11][4])
			r20 = (r23 + W[10][4])
			r23 = fma(0.0, r20, r17)
			r12 = (1.0 / r23)
			r23 = fma(0.0, r17, r20)
			r20 = (r23 * r12)
			r23 = (0.0 - W[18][2])
			r12 = fma(r20, W[18][4], r23)
			r20 = (1.0 / r12)
			r12 = (0.0 - W[18][3])
			r23 = fma(r20, r12, 0)
			r12 = (r23 * 0.20000000000000001)
			r23 = clamp(r12, 0.0, 1.0)
			K[19] = (r23 <= 0.0)
			if (not K[19]) then
			else
				K[10] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[22] * r8)
			r8 = (K[21] * r5)
			r5 = (K[23] * r7)
			r7 = (r8 * K[11])
			r9 = (r8 * K[18])
			r10 = (r8 * K[16])
			r8 = fma(r6, K[15], r7)
			r7 = fma(r6, K[20], r10)
			r10 = fma(r6, K[13], r9)
			r6 = fma(K[14], r5, r7)
			r7 = fma(K[17], r5, r8)
			r8 = fma(K[8], r5, r10)
			r10 = (r7 * W[13][1])
			r5 = (r7 * W[12][1])
			r9 = (r7 * W[14][1])
			r7 = fma(r6, W[13][2], r10)
			r10 = fma(r6, W[12][2], r5)
			r5 = fma(r6, W[14][2], r9)
			r6 = fma(r8, W[12][3], r10)
			r10 = (r6 + W[12][4])
			r6 = fma(r8, W[14][3], r5)
			r5 = (K[12] + r10)
			r10 = (r6 + W[14][4])
			r6 = fma(r8, W[13][3], r7)
			r8 = (K[7] + r10)
			r10 = (r6 + W[13][4])
			r6 = (K[9] + r10)
			r10 = (r5 * W[9][1])
			r7 = (r5 * W[10][1])
			r9 = (r5 * W[8][1])
			r11 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[10][2], r7)
			r7 = fma(r6, W[8][2], r9)
			r9 = fma(r8, W[9][3], r11)
			r11 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[8][3], r7)
			r7 = (r9 + W[9][4])
			r9 = (r5 * W[11][1])
			r5 = (r11 + W[10][4])
			r11 = (r10 + W[8][4])
			r10 = fma(r6, W[11][2], r9)
			r9 = fma(r8, W[11][3], r10)
			r8 = (r9 + W[11][4])
			r2 = r11
			r4 = r7
			r1 = r5
			r3 = r8
			if (not K[19]) then
			else
				r1 = K[10]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

