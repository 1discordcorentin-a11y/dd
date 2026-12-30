-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_bullet__trail_aka.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r13 = A.ScaleAttr[1]
			r14 = (r4 * r4)
			r15 = (r2 * r2)
			r16 = (r5 * r5)
			r17 = fma(r6, r6, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r8, r8, r16)
			r16 = fma(r9, r9, r17)
			r17 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r18 = fma(r11, r11, r15)
			r15 = sqrt(r17)
			r19 = mn(0.0, r12)
			r20 = sqrt(r18)
			r21 = (r19 + (-0.0))
			r19 = clamp(r21, 0.0, 1.0)
			r21 = (r14 > 0.0)
			r22 = (r15 > 0.0)
			r23 = (r19 + r13)
			r19 = (r20 > 0.0)
			r20 = r16
			r24 = r15
			r15 = r13
			r13 = r14
			r14 = r17
			if r21 then
				r25 = rsq(r16)
				r20 = r25
			end
			r25 = r20
			if r22 then
				r16 = rsq(r17)
				r24 = r16
			end
			r16 = r24
			if (not r21) then
				r15 = 0
			end
			K[19] = r15
			if r19 then
				r15 = rsq(r18)
				r18 = r15
			else
				r18 = 0
			end
			if (not r21) then
				r13 = 0
			end
			K[7] = r13
			if (not r22) then
				r16 = 0
			end
			K[9] = r16
			if (not r19) then
				r14 = 0
			end
			K[12] = r14
			if r21 then
				r14 = (r20 * r4)
				K[7] = r14
			end
			if r21 then
				r14 = (r20 * r6)
				K[19] = r14
			end
			if r21 then
				r21 = (r20 * r9)
				K[21] = r21
			else
				K[21] = 0
			end
			if r22 then
				r21 = (r16 * r2)
				K[28] = r21
			else
				K[28] = 0
			end
			if r22 then
				r21 = (r16 * r7)
				K[26] = r21
			else
				K[26] = 0
			end
			if r22 then
				r22 = (r16 * r10)
				K[9] = r22
			end
			if r19 then
				r22 = (r18 * r5)
				K[8] = r22
			else
				K[8] = 0
			end
			if r19 then
				r22 = (r18 * r8)
				r25 = r22
			end
			K[16] = r25
			if r19 then
				r25 = (r18 * r11)
				K[12] = r25
			end
			if (not r19) then
				K[16] = 0
			end
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = A.RandomAttr[2]
			r25 = A.RandomAttr[3]
			r18 = (r12 + r19)
			r22 = (r19 + r25)
			r16 = (r12 + r25)
			r21 = fma(r18, 0.5, (-0.5))
			r18 = (r1 * (-0.036525840746621956))
			r1 = fma(r22, 0.5, (-0.5))
			r22 = fma(r16, 0.5, (-0.5))
			r16 = (r1 * 0)
			r1 = (r22 * 0)
			r22 = (r12 * 2.0)
			r20 = floor(r22)
			r22 = (r3 + 0)
			r14 = (r20 < 0.0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.20000000298023224))
			r15 = fma(0.74999986961484144, r22, 1.6499999761581421)
			r24 = fma(0.74999986961484144, r22, 1.6499999761581421)
			r17 = fma(0.74999986961484144, r22, 1.6499999761581421)
			r22 = (r20 > 0.0)
			r20 = (r22 and 1.0 or 0.0)
			r22 = fma(r14, 0.39285721318150402, 1.7999999523162842)
			r26 = (r19 * 2.0)
			r27 = (r25 * 2.0)
			r28 = fma(r14, 0.39285721318150402, 1.7999999523162842)
			r29 = floor(r26)
			r26 = floor(r27)
			r27 = fma(r14, 0.39285721318150402, 1.7999999523162842)
			r14 = (r3 >= 0)
			r30 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r13)
			r13 = (r14 + r20)
			r20 = (r3 >= 0.20000000298023224)
			r14 = (r20 and 1.0 or 0.0)
			r20 = (r3 + (-0.47999998927116394))
			r31 = fma(r30, (-1.6499999761581421), 1.6499999761581421)
			r32 = exp2(r18)
			r18 = fma(r30, (-1.6499999761581421), 1.6499999761581421)
			r33 = (r29 < 0.0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma(0.17307698369555094, r20, 1.9099999666213989)
			r35 = (r29 > 0.0)
			r29 = (r35 and 1.0 or 0.0)
			r35 = fma(r30, (-1.6499999761581421), 1.6499999761581421)
			r36 = (r26 < 0.0)
			r37 = (r36 and 1.0 or 0.0)
			r36 = (0.0 - r14)
			r38 = fma(r30, r36, r30)
			r36 = (r26 > 0.0)
			r26 = (r36 and 1.0 or 0.0)
			r36 = fma(0.17307698369555094, r20, 1.9099999666213989)
			r30 = fma(0.17307698369555094, r20, 1.9099999666213989)
			r20 = (0.0 - r34)
			r34 = (r20 + r29)
			r29 = (r3 >= 0.47999998927116394)
			r20 = (r29 and 1.0 or 0.0)
			r29 = fma(r15, r38, r18)
			r18 = (0.0 - r37)
			r37 = (r18 + r26)
			r18 = (r21 * 0)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r39 = fma(r24, r38, r31)
			r24 = (0.0 - r20)
			r31 = fma(r14, r24, r14)
			r14 = fma(r17, r38, r35)
			r17 = (r34 * 0)
			r34 = (0.0 - r3)
			r35 = fma(r20, r34, r20)
			r34 = (r37 * 0)
			r37 = (r13 * 0)
			r13 = fma(r22, r31, r39)
			r22 = A.ScaleAttr[2]
			r39 = fma(r28, r31, r29)
			r29 = fma(r27, r31, r14)
			r31 = fma(r18, 2.0, 0)
			r18 = fma(r1, 2.0, 0)
			r1 = fma(r16, 2.0, (-0.052359879016876221))
			r16 = fma(r36, r35, r13)
			r13 = fma(r33, r35, r39)
			r39 = fma(r30, r35, r29)
			r29 = A.ScaleAttr[3]
			r30 = fma(r3, 2, r16)
			r16 = (r17 * r21)
			r35 = (r34 * r26)
			r33 = (r37 * r15)
			r36 = (r18 * r37)
			r37 = (r31 * r17)
			r17 = (r1 * r34)
			r34 = fma(r16, (-2.0), r21)
			r21 = fma(r35, (-2.0), r26)
			r26 = fma(r33, (-2.0), r15)
			r15 = (r25 + (-0.5))
			r25 = (r12 + (-0.5))
			r12 = (r19 + (-0.5))
			r19 = fma(r32, (-40.000038147009036), 40.000038147009036)
			r32 = fma(r36, (-2.0), r18)
			r18 = fma(r37, (-2.0), r31)
			r31 = fma(r15, 0, r26)
			r26 = fma(r25, 0, r34)
			r34 = fma(r17, (-2.0), r1)
			r17 = fma(r12, 0, r21)
			r12 = fma(r3, 2, r39)
			r39 = fma(r3, 2, r13)
			r13 = fma(r32, r19, r31)
			r32 = fma(r18, r19, r26)
			r18 = (r30 * r22)
			r22 = fma(r34, r19, r17)
			r19 = (r12 * r29)
			r29 = (r23 * r39)
			K[11] = (r18 * D[3][3])
			r18 = cos(r13)
			r23 = A.LocalPosAttr[1]
			r39 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			K[24] = (r29 * D[3][2])
			r29 = sin(r13)
			r13 = sin(r32)
			K[17] = (r19 * D[3][4])
			r19 = cos(r32)
			r32 = cos(r22)
			r34 = sin(r22)
			K[25] = (0.0 - r29)
			K[23] = (r18 * r19)
			r22 = (r19 * r32)
			r17 = (r13 * r34)
			K[18] = (r18 * r32)
			r30 = (r13 * r32)
			r32 = (r19 * r34)
			K[30] = (r18 * r34)
			r34 = A.EmtMat1Attr[4]
			K[20] = fma(r29, r22, r17)
			r19 = A.EmtMat0Attr[4]
			K[27] = (r18 * r13)
			r18 = (r9 * r23)
			r9 = (r6 * r23)
			r6 = (r4 * r23)
			r23 = (0.0 - r30)
			K[29] = fma(r29, r32, r23)
			r23 = (0.0 - r32)
			K[15] = fma(r29, r30, r23)
			K[22] = fma(r29, r17, r22)
			r29 = fma(r10, r39, r18)
			r18 = fma(r2, r39, r6)
			r6 = A.EmtMat2Attr[4]
			r2 = fma(r7, r39, r9)
			r9 = fma(r5, r12, r18)
			r18 = fma(r8, r12, r2)
			r2 = fma(r11, r12, r29)
			K[10] = (r9 + r19)
			K[13] = (r18 + r34)
			K[14] = (r2 + r6)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r5)
			r5 = (K[24] * r8)
			r8 = (K[17] * r7)
			r7 = (r6 * K[25])
			r9 = (r6 * K[23])
			r10 = fma(r5, K[18], r7)
			r7 = fma(r5, K[20], r9)
			r9 = fma(K[30], r8, r10)
			r10 = (r6 * K[27])
			r11 = (0.0 * r6)
			r6 = fma(K[29], r8, r7)
			r7 = (0.0 + r9)
			r9 = fma(r5, K[15], r10)
			r10 = fma(0.0, r5, r11)
			r5 = (0.0 + r6)
			r6 = (r7 * K[7])
			r11 = fma(K[22], r8, r9)
			r9 = (r7 * K[19])
			r12 = fma(0.0, r8, r10)
			r8 = (r7 * K[21])
			r7 = fma(r5, K[28], r6)
			r6 = (0.0 + r11)
			r11 = fma(r5, K[26], r9)
			r9 = (r12 + 1.0)
			r12 = fma(r6, K[8], r7)
			r7 = fma(r5, K[9], r8)
			r8 = fma(r6, K[16], r11)
			r11 = fma(K[10], r9, r12)
			r12 = fma(r6, K[12], r7)
			r6 = fma(K[13], r9, r8)
			r8 = (r11 * W[0][1])
			r7 = (r11 * W[1][1])
			r5 = (r11 * W[2][1])
			r10 = fma(K[14], r9, r12)
			r9 = fma(r6, W[0][2], r8)
			r8 = fma(r6, W[1][2], r7)
			r7 = fma(r6, W[2][2], r5)
			r5 = (r11 * W[3][1])
			r12 = fma(r10, W[0][3], r9)
			r9 = fma(r10, W[1][3], r8)
			r8 = fma(r10, W[2][3], r7)
			r7 = fma(r6, W[3][2], r5)
			r5 = (r12 + W[0][4])
			r12 = (r9 + W[1][4])
			r9 = (r8 + W[2][4])
			r8 = fma(r10, W[3][3], r7)
			r7 = (r5 * W[7][1])
			r13 = (r5 * W[6][1])
			r5 = (r9 + 0.20000000298023224)
			r9 = (r8 + W[3][4])
			r8 = (r11 * W[9][1])
			r14 = fma(r12, W[7][2], r7)
			r7 = fma(r12, W[6][2], r13)
			r12 = (r11 * W[11][1])
			r13 = (r11 * W[8][1])
			r11 = fma(r6, W[9][2], r8)
			r8 = fma(r5, W[7][3], r14)
			r14 = fma(r5, W[6][3], r7)
			r5 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[8][2], r13)
			r6 = fma(r10, W[9][3], r11)
			r11 = fma(r9, W[7][4], r8)
			r8 = fma(r9, W[6][4], r14)
			r9 = (1.0 / r11)
			r11 = fma(r10, W[11][3], r5)
			r5 = fma(r10, W[8][3], r12)
			r10 = (r6 + W[9][4])
			r6 = (r11 + W[11][4])
			r11 = (r5 + W[8][4])
			r5 = (r8 * r9)
			r8 = (r5 * r6)
			r3 = r11
			r4 = r10
			r1 = r8
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

