-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_bullet__trail_ao.lua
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.RandomAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r13 = A.ScaleAttr[1]
			r21 = (r14 > 0.0)
			r22 = (r19 > 0.0)
			r19 = r15
			r23 = r14
			r14 = r16
			r24 = r13
			if r20 then
				r25 = rsq(r15)
				r19 = r25
			end
			r25 = r19
			if r21 then
				r15 = rsq(r16)
				r23 = r15
			end
			if r22 then
				r15 = rsq(r17)
				r17 = r15
			else
				r17 = 0
			end
			if (not r22) then
				r14 = 0
			end
			r15 = (r18 + r13)
			K[18] = r14
			if (not r22) then
				r24 = 0
			end
			K[14] = r24
			if r20 then
				r24 = (r19 * r4)
				K[8] = r24
			else
				K[8] = 0
			end
			if r20 then
				r24 = (r19 * r6)
				K[27] = r24
			else
				K[27] = 0
			end
			if r20 then
				r20 = (r19 * r9)
				K[11] = r20
			else
				K[11] = 0
			end
			if r21 then
				r20 = (r23 * r2)
				K[26] = r20
			else
				K[26] = 0
			end
			if r21 then
				r20 = (r23 * r7)
				K[24] = r20
			else
				K[24] = 0
			end
			if r21 then
				r20 = (r23 * r10)
				r25 = r20
			end
			K[20] = r25
			if r22 then
				r25 = (r17 * r5)
				K[25] = r25
			else
				K[25] = 0
			end
			if r22 then
				r25 = (r17 * r8)
				K[14] = r25
			end
			if r22 then
				r22 = (r17 * r11)
				K[18] = r22
			end
			if (not r21) then
				K[20] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r17 = (r12 * 2.0)
			r25 = floor(r17)
			r17 = (r12 + r21)
			r20 = (r21 + r22)
			r23 = (r12 + r22)
			r19 = fma(r17, 0.5, (-0.5))
			r17 = fma(r20, 0.5, (-0.5))
			r20 = fma(r23, 0.5, (-0.5))
			r23 = (r25 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r25 > 0.0)
			r25 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.20000000298023224))
			r14 = (r19 * 0)
			r19 = (r3 + 0)
			r13 = (0.0 - r24)
			r24 = (r13 + r25)
			r25 = fma(0.74999986961484144, r19, 1.6499999761581421)
			r13 = fma(0.74999986961484144, r19, 1.6499999761581421)
			r18 = fma(0.74999986961484144, r19, 1.6499999761581421)
			r19 = (r21 * 2.0)
			r16 = fma(r23, 0.39285721318150402, 1.7999999523162842)
			r26 = floor(r19)
			r19 = (r22 * 2.0)
			r27 = fma(r23, 0.39285721318150402, 1.7999999523162842)
			r28 = floor(r19)
			r19 = fma(r23, 0.39285721318150402, 1.7999999523162842)
			r23 = (r3 >= 0)
			r29 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.47999998927116394))
			r30 = (r1 * (-0.036525840746621956))
			r1 = (r3 >= 0.20000000298023224)
			r31 = (r1 and 1.0 or 0.0)
			r1 = (r24 * 0)
			r24 = fma(r29, (-1.6499999761581421), 1.6499999761581421)
			r32 = fma(r29, (-1.6499999761581421), 1.6499999761581421)
			r33 = fma(r29, (-1.6499999761581421), 1.6499999761581421)
			r34 = fma(0.17307698369555094, r23, 1.9099999666213989)
			r35 = (0.0 - r31)
			r36 = fma(r29, r35, r29)
			r29 = fma(0.17307698369555094, r23, 1.9099999666213989)
			r35 = (r26 < 0.0)
			r37 = (r35 and 1.0 or 0.0)
			r35 = fma(0.17307698369555094, r23, 1.9099999666213989)
			r23 = (r26 > 0.0)
			r26 = (r23 and 1.0 or 0.0)
			r23 = (r28 < 0.0)
			r38 = (r23 and 1.0 or 0.0)
			r23 = (r28 > 0.0)
			r28 = (r23 and 1.0 or 0.0)
			r23 = fma(r25, r36, r24)
			r25 = (r3 >= 0.47999998927116394)
			r24 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r37)
			r37 = (r25 + r26)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r39 = A.InitRotateAttr[3]
			r40 = fma(r13, r36, r32)
			r13 = (0.0 - r38)
			r38 = (r13 + r28)
			r28 = fma(r18, r36, r33)
			r18 = A.ScaleAttr[2]
			r36 = (0.0 - r24)
			r33 = fma(r31, r36, r31)
			r31 = (r20 * 0)
			r20 = exp2(r30)
			r30 = (r38 * 0)
			r38 = (r17 * 0)
			r17 = fma(r14, 2.0, 0)
			r14 = fma(r27, r33, r23)
			r23 = (0.0 - r3)
			r27 = fma(r24, r23, r24)
			r24 = fma(r16, r33, r40)
			r16 = (r37 * 0)
			r37 = fma(r19, r33, r28)
			r33 = A.EmtMat0Attr[4]
			r28 = fma(r31, 2.0, 0)
			r31 = fma(r38, 2.0, 0)
			r38 = fma(r34, r27, r14)
			r34 = fma(r29, r27, r24)
			r24 = (r17 * r16)
			r29 = fma(r35, r27, r37)
			r35 = A.ScaleAttr[3]
			r37 = (r30 * r25)
			r27 = (r1 * r39)
			r14 = (r16 * r26)
			r16 = (r28 * r1)
			r1 = (r31 * r30)
			r30 = fma(r20, (-40.000038147009036), 40.000038147009036)
			r20 = fma(r37, (-2.0), r25)
			r25 = fma(r27, (-2.0), r39)
			r39 = (r22 + (-0.5))
			r22 = (r21 + (-0.5))
			r21 = fma(r14, (-2.0), r26)
			r26 = (r12 + (-0.5))
			r12 = fma(r16, (-2.0), r28)
			r28 = fma(r1, (-2.0), r31)
			r31 = fma(r39, 0, r25)
			r25 = fma(r22, 0, r20)
			r22 = fma(r24, (-2.0), r17)
			r24 = fma(r26, 0, r21)
			r21 = fma(r3, 2, r34)
			r34 = fma(r3, 2, r38)
			r38 = fma(r12, r30, r31)
			r12 = fma(r28, r30, r25)
			r25 = fma(r3, 2, r29)
			r3 = fma(r22, r30, r24)
			r22 = (r21 * r18)
			r18 = (r15 * r34)
			r15 = cos(r38)
			r34 = (r25 * r35)
			r25 = sin(r38)
			r38 = cos(r12)
			K[28] = (r22 * D[3][3])
			r22 = sin(r12)
			K[9] = (r18 * D[3][2])
			r18 = cos(r3)
			r12 = sin(r3)
			K[15] = (r34 * D[3][4])
			r34 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			K[22] = (r15 * r38)
			K[23] = (0.0 - r25)
			K[21] = (r15 * r18)
			r21 = (r18 * r38)
			r30 = (r12 * r22)
			r24 = (r18 * r22)
			K[7] = (r15 * r22)
			r22 = (r12 * r38)
			K[29] = fma(r25, r21, r30)
			K[30] = (r15 * r12)
			r12 = (0.0 - r24)
			K[12] = fma(r25, r22, r12)
			r12 = (0.0 - r22)
			K[13] = fma(r25, r24, r12)
			r12 = A.EmtMat1Attr[4]
			K[10] = fma(r25, r30, r21)
			r30 = (r4 * r34)
			r4 = (r6 * r34)
			r6 = (r9 * r34)
			r34 = A.EmtMat2Attr[4]
			r9 = fma(r2, r3, r30)
			r30 = fma(r7, r3, r4)
			r4 = fma(r10, r3, r6)
			r10 = fma(r5, r35, r9)
			r5 = fma(r8, r35, r30)
			K[19] = (r10 + r33)
			r33 = fma(r11, r35, r4)
			K[17] = (r5 + r12)
			K[16] = (r33 + r34)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[28] * r5)
			r5 = (K[9] * r8)
			r8 = (K[15] * r7)
			r7 = (r6 * K[23])
			r9 = fma(r5, K[22], r7)
			r7 = (r6 * K[21])
			r10 = fma(K[7], r8, r9)
			r9 = fma(r5, K[29], r7)
			r7 = (r6 * K[30])
			r11 = (0.0 + r10)
			r10 = (0.0 * r6)
			r6 = fma(K[13], r8, r9)
			r9 = fma(r5, K[12], r7)
			r7 = (r11 * K[8])
			r12 = (0.0 + r6)
			r6 = fma(K[10], r8, r9)
			r9 = fma(0.0, r5, r10)
			r10 = fma(r12, K[26], r7)
			r7 = (0.0 + r6)
			r6 = fma(0.0, r8, r9)
			r8 = (r11 * K[27])
			r9 = (r11 * K[11])
			r11 = fma(r7, K[25], r10)
			r10 = (r6 + 1.0)
			r6 = fma(r12, K[24], r8)
			r8 = fma(r12, K[20], r9)
			r9 = fma(K[19], r10, r11)
			r11 = fma(r7, K[14], r6)
			r6 = fma(r7, K[18], r8)
			r7 = (r9 * W[11][1])
			r8 = (r9 * W[10][1])
			r12 = (r9 * W[9][1])
			r5 = fma(K[17], r10, r11)
			r11 = (r9 * W[8][1])
			r9 = fma(K[16], r10, r6)
			r6 = fma(r5, W[11][2], r7)
			r7 = fma(r5, W[10][2], r8)
			r8 = fma(r5, W[9][2], r12)
			r12 = fma(r5, W[8][2], r11)
			r11 = fma(r9, W[11][3], r6)
			r6 = fma(r9, W[10][3], r7)
			r7 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r12)
			r12 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r7 + W[9][4])
			r7 = (r8 + W[8][4])
			r3 = r7
			r2 = r6
			r1 = r11
			r4 = r12
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

