-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_bullet__glow.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[24] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[30] = r6
			else
				K[30] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[14] = r9
			else
				K[14] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[24] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r9 < 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r13 = (0.0 - r6)
			r6 = (r13 + r9)
			r9 = fma(r10, 4.0259997588140628, 0.19697000086307526)
			r13 = fma(r10, 4.0259997588140628, 0.19697000086307526)
			r14 = fma(r10, 4.0259997588140628, 0.19697000086307526)
			r10 = (r2 * 2.0)
			r15 = (r3 + (-0.070000000298023224))
			r16 = floor(r10)
			r10 = (r3 + (-0.43999999761581421))
			r17 = (r3 + (-0.15999999642372131))
			r18 = fma(2.087556081143449, r15, 0.47878998517990112)
			r19 = fma(2.087556081143449, r15, 0.47878998517990112)
			r20 = fma(2.087556081143449, r15, 0.47878998517990112)
			r15 = (r11 * 2.0)
			r21 = fma(0.24239993095397949, r10, 0.88485002517700195)
			r22 = floor(r15)
			r15 = fma(0.24239993095397949, r10, 0.88485002517700195)
			r23 = fma(0.24239993095397949, r10, 0.88485002517700195)
			r10 = fma(1.1868332351512418, r17, 0.66667002439498901)
			r24 = fma(1.1868332351512418, r17, 0.66667002439498901)
			r25 = fma(1.1868332351512418, r17, 0.66667002439498901)
			r17 = (r16 < 0.0)
			r26 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.2800000011920929))
			r27 = (r3 + (-0.68999999761581421))
			r28 = (r16 > 0.0)
			r16 = (r28 and 1.0 or 0.0)
			r28 = fma(0.4735000537373138, r17, 0.8090900182723999)
			r29 = fma(0.4735000537373138, r17, 0.8090900182723999)
			r30 = fma(0.4735000537373138, r17, 0.8090900182723999)
			r17 = fma(0.17596771504826919, r27, 0.94545000791549683)
			r31 = fma(0.17596771504826919, r27, 0.94545000791549683)
			r32 = fma(0.17596771504826919, r27, 0.94545000791549683)
			r27 = (0.0 - r26)
			r26 = (r27 + r16)
			r16 = (r22 < 0.0)
			r27 = (r16 and 1.0 or 0.0)
			r16 = (r22 > 0.0)
			r22 = (r16 and 1.0 or 0.0)
			r16 = (r3 >= 0)
			r33 = (r16 and 1.0 or 0.0)
			r16 = (r3 >= 0.070000000298023224)
			r34 = (r16 and 1.0 or 0.0)
			r16 = (r12 * 0)
			r12 = (0.0 - r27)
			r27 = (r12 + r22)
			r12 = fma(r33, (-0.19697000086307526), 0.19697000086307526)
			r22 = fma(r33, (-0.19697000086307526), 0.19697000086307526)
			r35 = fma(r33, (-0.19697000086307526), 0.19697000086307526)
			r36 = (0.0 - r34)
			r37 = fma(r33, r36, r33)
			r36 = (r3 >= 0.15999999642372131)
			r33 = (r36 and 1.0 or 0.0)
			r36 = (r5 * 0)
			r5 = fma(r16, 2.0, 0)
			r16 = (r7 * 0)
			r7 = (r3 >= 0.2800000011920929)
			r38 = (r7 and 1.0 or 0.0)
			r7 = fma(r9, r37, r12)
			r9 = fma(r13, r37, r35)
			r35 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r39 = (0.0 - r33)
			r40 = fma(r34, r39, r34)
			r34 = fma(r14, r37, r22)
			r14 = (r27 * 0)
			r27 = fma(r36, 2.0, 0)
			r36 = fma(r16, 2.0, 0)
			r16 = (0.0 - r38)
			r37 = fma(r33, r16, r33)
			r16 = fma(r18, r40, r7)
			r7 = fma(r19, r40, r9)
			r9 = (r6 * 1)
			r6 = fma(r20, r40, r34)
			r40 = A.ScaleAttr[4]
			r34 = (r27 * r14)
			r20 = (r26 * 0)
			r26 = fma(r10, r37, r16)
			r16 = fma(r24, r37, r7)
			r7 = fma(r25, r37, r6)
			r37 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r24 = fma(r34, (-2.0), r27)
			r34 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r19 = (r3 >= 0.43999999761581421)
			r18 = (r19 and 1.0 or 0.0)
			r19 = (r1 + D[2][4])
			r33 = (r5 * r20)
			r22 = (r14 * r13)
			r14 = (r20 * r35)
			r20 = (0.0 - r18)
			r39 = fma(r38, r20, r38)
			r38 = (r19 * r19)
			r20 = fma(r33, (-2.0), r5)
			r33 = (r36 * r9)
			r5 = (r9 * r12)
			r9 = fma(r14, (-2.0), r35)
			r14 = fma(r28, r39, r26)
			r26 = (r38 * 0)
			r38 = fma(r29, r39, r16)
			r16 = fma(r33, (-2.0), r36)
			r36 = (r11 + (-0.5))
			r11 = fma(r30, r39, r7)
			r7 = fma(r22, (-2.0), r13)
			r22 = (r26 * 0.5)
			r13 = (r22 * (-1))
			r22 = (r26 * 0.5)
			r30 = (r22 * 0)
			r22 = fma(r5, (-2.0), r12)
			r12 = (r4 + (-0.5))
			r4 = (r3 >= 0.68999999761581421)
			r5 = (r4 and 1.0 or 0.0)
			r4 = (r26 * 0.5)
			r26 = (r4 * 0)
			r4 = (0.0 - r5)
			r39 = fma(r18, r4, r18)
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = (r2 + (-0.5))
			r2 = fma(r19, r37, r26)
			r37 = A.ScaleAttr[3]
			r26 = fma(r12, 0, r9)
			r12 = A.ScaleAttr[2]
			r9 = fma(r21, r39, r14)
			r14 = (0.0 - r3)
			r21 = fma(r5, r14, r5)
			r5 = fma(r36, 0, r22)
			r22 = fma(r4, 6.2831854820251465, r7)
			r4 = fma(r23, r39, r11)
			r23 = fma(r15, r39, r38)
			r38 = fma(r19, r25, r30)
			r25 = fma(r17, r21, r9)
			r17 = fma(r16, r1, r5)
			r5 = fma(r24, r1, r22)
			r24 = fma(r32, r21, r4)
			r4 = fma(r31, r21, r23)
			r21 = fma(r20, r1, r26)
			r20 = fma(r3, 1, r25)
			r25 = fma(r19, r6, r13)
			r19 = fma(r38, r40, r10)
			r38 = cos(r5)
			r10 = sin(r5)
			r5 = fma(r3, 1, r24)
			r24 = cos(r17)
			r6 = (r8 * r20)
			r8 = sin(r17)
			r17 = fma(r2, r40, r34)
			r34 = fma(r3, 1, r4)
			r3 = fma(r25, r40, r27)
			r40 = (r5 * r37)
			K[17] = sin(r21)
			K[16] = (r6 * D[3][2])
			r6 = (r17 * D[6][1])
			r5 = (r17 * D[4][1])
			r37 = (r34 * r12)
			r34 = cos(r21)
			r21 = (r17 * D[5][1])
			r17 = (r24 * r10)
			r12 = fma(r3, D[6][2], r6)
			r6 = fma(r3, D[4][2], r5)
			K[22] = (r37 * D[3][3])
			r37 = (r38 * r8)
			r5 = fma(r3, D[5][2], r21)
			r21 = (r38 * r24)
			r3 = (r8 * r10)
			r25 = (0.0 - r37)
			K[7] = fma(K[17], r17, r25)
			K[28] = (r40 * D[3][4])
			K[26] = (r34 * r24)
			K[9] = (r34 * r10)
			K[8] = fma(K[17], r3, r21)
			K[11] = (r34 * r38)
			K[13] = (r34 * r8)
			K[15] = fma(K[17], r21, r3)
			r21 = fma(r19, D[6][3], r12)
			r12 = (0.0 - r17)
			K[18] = fma(K[17], r37, r12)
			r37 = fma(r19, D[4][3], r6)
			r6 = fma(r19, D[5][3], r5)
			K[10] = (r37 + D[4][4])
			K[21] = (r6 + D[5][4])
			K[19] = (r21 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r6)
			r6 = (K[22] * r8)
			r8 = (K[7] * r6)
			r9 = (K[28] * r7)
			r7 = (r6 * K[26])
			r10 = fma(K[8], r5, r8)
			r8 = (K[15] * r6)
			r11 = fma(r5, K[13], r7)
			r7 = fma(K[9], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(K[18], r5, r8)
			r8 = (0.0 - r9)
			r12 = fma(K[17], r8, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r5 = fma(K[11], r9, r6)
			r6 = (0.0 + r12)
			r12 = (r11 * K[29])
			r10 = fma(0.0, r9, r7)
			r7 = (r11 * K[30])
			r9 = (0.0 + r5)
			r5 = fma(r6, K[23], r12)
			r12 = (r11 * K[27])
			r11 = (r10 + 1.0)
			r10 = fma(r6, K[25], r7)
			r7 = fma(r9, K[20], r5)
			r5 = fma(r6, K[12], r12)
			r12 = fma(r9, K[14], r10)
			r10 = fma(K[10], r11, r7)
			r7 = fma(r9, K[24], r5)
			r5 = fma(K[21], r11, r12)
			r12 = (r10 * W[9][1])
			r9 = fma(K[19], r11, r7)
			r7 = (r10 * W[8][1])
			r11 = (r10 * W[10][1])
			r6 = fma(r5, W[9][2], r12)
			r12 = (r10 * W[11][1])
			r10 = fma(r5, W[8][2], r7)
			r7 = fma(r9, W[9][3], r6)
			r6 = fma(r5, W[10][2], r11)
			r11 = fma(r9, W[8][3], r10)
			r10 = fma(r5, W[11][2], r12)
			r12 = (r7 + W[9][4])
			r7 = fma(r9, W[10][3], r6)
			r6 = (r11 + W[8][4])
			r11 = fma(r9, W[11][3], r10)
			r9 = (r7 + W[10][4])
			r7 = (r11 + W[11][4])
			r2 = r6
			r3 = r12
			r1 = r9
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

