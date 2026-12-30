-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_muzzle__shock2.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[12] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[13] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[26] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[12] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[25] = r2
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[21] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[23] = r2
			else
				K[23] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[21] = r2
			end
			if (not r9) then
				K[9] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 * 2.0)
			r12 = floor(r13)
			r13 = (r4 + r9)
			r11 = (r9 + r2)
			r8 = (r4 + r2)
			r5 = fma(r13, 0.5, (-0.5))
			r13 = fma(r11, 0.5, (-0.5))
			r11 = fma(r8, 0.5, (-0.5))
			r8 = (r2 * 2.0)
			r10 = floor(r8)
			r8 = (r12 < 0.0)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (r12 > 0.0)
			r12 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			r6 = (0.0 - r7)
			r7 = (r6 + r12)
			r6 = (r9 * 2.0)
			r12 = fma(r8, 2.7142865201648365, 1)
			r15 = floor(r6)
			r6 = fma(r8, 2.7142865201648365, 1)
			r16 = fma(r8, 2.7142865201648365, 1)
			r8 = (r3 + (-0.15999999642372131))
			r17 = (r3 + (-0.070000000298023224))
			r18 = (r15 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r8, 0.61538405108026539, 1.3400000333786011)
			r20 = fma(r8, 0.61538405108026539, 1.3400000333786011)
			r21 = fma(r8, 0.61538405108026539, 1.3400000333786011)
			r8 = (r15 > 0.0)
			r15 = (r8 and 1.0 or 0.0)
			r8 = fma(1.6666664735034575, r17, 1.190000057220459)
			r22 = fma(1.6666664735034575, r17, 1.190000057220459)
			r23 = (r10 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(1.6666664735034575, r17, 1.190000057220459)
			r17 = (r10 > 0.0)
			r10 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r19)
			r19 = (r17 + r15)
			r15 = (r3 >= 0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.28999999165534973))
			r25 = (r3 >= 0.070000000298023224)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r24)
			r24 = (r25 + r10)
			r25 = (r5 * 0)
			r5 = (r13 * 0)
			r13 = (r11 * 0)
			r11 = fma(r15, 0.11267611545788939, 1.4199999570846558)
			r10 = fma(r15, 0.11267611545788939, 1.4199999570846558)
			r27 = fma(r15, 0.11267611545788939, 1.4199999570846558)
			r15 = fma(r17, (-1), 1)
			r28 = fma(r17, (-1), 1)
			r29 = (0.0 - r26)
			r30 = fma(r17, r29, r17)
			r29 = fma(r25, 2.0, 0)
			r25 = (r3 >= 0.15999999642372131)
			r31 = (r25 and 1.0 or 0.0)
			r25 = fma(r5, 2.0, 0)
			r5 = fma(r13, 2.0, 0)
			r13 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = fma(r6, r30, r28)
			r28 = fma(r17, (-1), 1)
			r17 = fma(r12, r30, r15)
			r12 = (0.0 - r31)
			r15 = fma(r26, r12, r26)
			r12 = (r19 * 0)
			r19 = (r3 >= 0.28999999165534973)
			r26 = (r19 and 1.0 or 0.0)
			r19 = fma(r16, r30, r28)
			r30 = (r7 * 0)
			r7 = fma(r8, r15, r17)
			r8 = (0.0 - r26)
			r17 = fma(r31, r8, r31)
			r31 = fma(r23, r15, r19)
			r23 = fma(r22, r15, r34)
			r15 = A.ScaleAttr[2]
			r22 = (r29 * r12)
			r34 = (r24 * 0)
			r24 = fma(r18, r17, r7)
			r18 = fma(r21, r17, r31)
			r21 = fma(r20, r17, r23)
			r20 = A.ScaleAttr[3]
			r23 = fma(r22, (-2.0), r29)
			r29 = A.ScaleAttr[4]
			r22 = (r12 * r13)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r19 = (r25 * r34)
			r8 = (r5 * r30)
			r16 = (r30 * r33)
			r30 = fma(r22, (-2.0), r13)
			r13 = (r34 * r32)
			r34 = fma(r19, (-2.0), r25)
			r25 = (0.0 - r3)
			r19 = fma(r26, r25, r26)
			r26 = fma(r16, (-2.0), r33)
			r33 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r8, (-2.0), r5)
			r5 = fma(r11, r19, r24)
			r24 = fma(r10, r19, r21)
			r21 = fma(r27, r19, r18)
			r27 = fma(r33, 0, r26)
			r33 = fma(r13, (-2.0), r32)
			r32 = fma(r2, 0, r30)
			r30 = (r9 + (-0.5))
			r9 = ((-0.074000599547213899) * r7)
			r2 = exp2(r9)
			r9 = fma((-19.495720694526682), r2, 19.495720694526682)
			r2 = (0.0 - r9)
			r9 = (r2 + r7)
			r2 = (r9 * 19.999995231629555)
			r9 = (r2 * 0)
			r2 = (r9 * 0)
			r13 = (r9 * (-1))
			r26 = (r9 * 0)
			r9 = ((-0.074000599547213899) * r7)
			r7 = exp2(r9)
			r9 = fma(r7, (-19.999995231629555), 19.999995231629555)
			r7 = fma(r30, 0, r33)
			r33 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r19 = fma(r3, 1.5, r5)
			r5 = fma(r3, 1.5, r24)
			r24 = fma(r23, r1, r32)
			r32 = fma(r4, r1, r27)
			r27 = fma(r3, 1.5, r21)
			r21 = fma(r34, r1, r7)
			r7 = (r14 * r19)
			r14 = (r5 * r15)
			r5 = fma(r9, r12, r2)
			r2 = sin(r24)
			r12 = (r27 * r20)
			r20 = cos(r32)
			r27 = sin(r32)
			K[30] = (r7 * D[3][2])
			r7 = cos(r24)
			K[18] = (r14 * D[3][3])
			r14 = cos(r21)
			r24 = fma(r9, r31, r26)
			r26 = sin(r21)
			r21 = fma(r9, r17, r13)
			K[7] = (r12 * D[3][4])
			r12 = fma(r5, r29, r33)
			r5 = fma(r21, r29, r30)
			r21 = fma(r24, r29, r18)
			K[8] = (r20 * r7)
			r29 = (r7 * r14)
			r24 = (r2 * r14)
			K[11] = (r20 * r14)
			r14 = (r2 * r26)
			K[10] = (0.0 - r27)
			r18 = (r7 * r26)
			K[28] = (r20 * r2)
			K[16] = (r20 * r26)
			K[15] = fma(r27, r29, r14)
			r20 = (0.0 - r18)
			K[20] = fma(r27, r24, r20)
			r20 = (0.0 - r24)
			K[27] = fma(r27, r18, r20)
			K[24] = fma(r27, r14, r29)
			r27 = (r12 * D[4][1])
			r14 = (r12 * D[6][1])
			r29 = (r12 * D[5][1])
			r12 = fma(r5, D[4][2], r27)
			r27 = fma(r5, D[5][2], r29)
			r29 = fma(r21, D[4][3], r12)
			r12 = fma(r5, D[6][2], r14)
			r5 = fma(r21, D[5][3], r27)
			K[14] = (r29 + D[4][4])
			r29 = fma(r21, D[6][3], r12)
			K[19] = (r5 + D[5][4])
			K[17] = (r29 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r5 = fma(0.5, (-1), r6)
			r6 = (K[30] * r8)
			r8 = (K[18] * r5)
			r5 = (K[7] * r7)
			r7 = (r8 * K[10])
			r9 = (r8 * K[8])
			r10 = fma(r6, K[11], r7)
			r7 = (r8 * K[28])
			r11 = fma(r6, K[15], r9)
			r9 = fma(K[16], r5, r10)
			r10 = (0.0 * r8)
			r8 = fma(r6, K[20], r7)
			r7 = fma(K[27], r5, r11)
			r11 = (0.0 + r9)
			r9 = fma(K[24], r5, r8)
			r8 = fma(0.0, r6, r10)
			r6 = (0.0 + r7)
			r7 = (r11 * K[22])
			r10 = (r11 * K[29])
			r12 = fma(0.0, r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(r6, K[13], r7)
			r7 = (r11 * K[12])
			r11 = fma(r6, K[26], r10)
			r10 = fma(r8, K[9], r9)
			r9 = (r12 + 1.0)
			r12 = fma(r6, K[25], r7)
			r6 = fma(r8, K[23], r11)
			r11 = fma(K[14], r9, r10)
			r10 = fma(r8, K[21], r12)
			r8 = fma(K[19], r9, r6)
			r6 = (r11 * W[0][1])
			r12 = (r11 * W[1][1])
			r7 = fma(K[17], r9, r10)
			r9 = (r11 * W[2][1])
			r10 = fma(r8, W[0][2], r6)
			r6 = fma(r8, W[1][2], r12)
			r12 = (r11 * W[3][1])
			r5 = fma(r8, W[2][2], r9)
			r9 = fma(r7, W[0][3], r10)
			r10 = (r11 * W[9][1])
			r13 = (r11 * W[8][1])
			r14 = fma(r7, W[1][3], r6)
			r6 = fma(r8, W[3][2], r12)
			r12 = fma(r7, W[2][3], r5)
			r5 = (r9 + W[0][4])
			r9 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[8][2], r13)
			r13 = (r14 + W[1][4])
			r14 = (r12 + W[2][4])
			r12 = (r5 * W[7][1])
			r15 = fma(r7, W[3][3], r6)
			r6 = (r5 * W[6][1])
			r5 = fma(r7, W[9][3], r9)
			r9 = fma(r7, W[8][3], r10)
			r10 = (r14 + 0)
			r14 = fma(r13, W[7][2], r12)
			r12 = (r15 + W[3][4])
			r15 = fma(r13, W[6][2], r6)
			r6 = (r11 * W[11][1])
			r11 = fma(r10, W[7][3], r14)
			r14 = (r9 + W[8][4])
			r9 = fma(r10, W[6][3], r15)
			r15 = fma(r8, W[11][2], r6)
			r8 = fma(r12, W[7][4], r11)
			r11 = (r5 + W[9][4])
			r5 = (1.0 / r8)
			r8 = fma(r12, W[6][4], r9)
			r2 = r14
			r4 = r11
			r11 = fma(r7, W[11][3], r15)
			r15 = (r11 + W[11][4])
			r11 = (r8 * r5)
			r8 = (r11 * r15)
			r1 = r8
			r3 = r15
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

