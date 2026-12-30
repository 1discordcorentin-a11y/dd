-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_hit__trailmesh01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r4 = (D[9][1] * D[9][1])
			r2 = (D[10][1] * D[10][1])
			r5 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r6 = fma(D[9][3], D[9][3], r5)
			r5 = fma(D[10][3], D[10][3], r4)
			r4 = sqrt(r6)
			r7 = sqrt(r5)
			r8 = (r4 > 0.0)
			r4 = A.ScaleAttr[1]
			r9 = (r7 > 0.0)
			r7 = mn(0.0, r2)
			r10 = (r7 + (-0.0))
			r7 = clamp(r10, 0.0, 1.0)
			if r8 then
				r10 = rsq(r6)
				r6 = r10
			else
				r6 = 0
			end
			r10 = r6
			if r9 then
				r6 = rsq(r5)
				r5 = r6
			else
				r5 = 0
			end
			r6 = r5
			if (not r8) then
				r10 = 0
			end
			r5 = r10
			if (not r9) then
				r6 = 0
			end
			r11 = (r7 + r4)
			r7 = r6
			if r8 then
				r4 = (r10 * D[10][2])
				r12 = r4
			else
				r12 = 0
			end
			if r8 then
				r4 = (r10 * D[9][2])
				r13 = r4
			else
				r13 = 0
			end
			if r9 then
				r4 = (r6 * D[10][3])
				r14 = r4
			else
				r14 = 0
			end
			if r9 then
				r4 = (r6 * D[9][3])
				r15 = r4
			else
				r15 = 0
			end
			if r8 then
				r8 = (r10 * D[8][2])
				r5 = r8
			end
			r8 = r5
			if r9 then
				r9 = (r6 * D[8][3])
				r7 = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.LocalDiffAttr[1]
			r6 = A.LocalDiffAttr[2]
			r10 = A.LocalDiffAttr[3]
			r4 = (r2 * 2.0)
			r16 = floor(r4)
			r4 = (r9 * D[6][1])
			r17 = (r9 * D[5][1])
			r18 = (r9 * D[4][1])
			r9 = (r3 + (-0.11999999731779099))
			r19 = fma(r6, D[6][2], r4)
			r4 = fma(r6, D[5][2], r17)
			r17 = fma(r6, D[4][2], r18)
			r18 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r20 = fma(2.3076923517785826, r9, 0.69999998807907104)
			r21 = fma(2.3076923517785826, r9, 0.69999998807907104)
			r22 = fma(r10, D[6][3], r19)
			r19 = (r16 < 0.0)
			r23 = (r19 and 1.0 or 0.0)
			r19 = (r16 > 0.0)
			r16 = (r19 and 1.0 or 0.0)
			r19 = (r6 * 2.0)
			r24 = floor(r19)
			r19 = (0.0 - r23)
			r23 = (r19 + r16)
			r19 = (r3 + 0)
			r16 = fma(r10, D[5][3], r4)
			r4 = fma(2.3076923517785826, r9, 0.69999998807907104)
			r9 = (r18 * 2.0)
			r25 = fma(r10, D[4][3], r17)
			r17 = floor(r9)
			r9 = fma(5.8333333643774194, r19, 0)
			r10 = fma(5.8333333643774194, r19, 0)
			r26 = fma(5.8333333643774194, r19, 0)
			r19 = (r24 < 0.0)
			r27 = (r19 and 1.0 or 0.0)
			r19 = (r24 > 0.0)
			r24 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.87999999523162842))
			r28 = (r3 + (-0.25))
			r29 = (r3 + (-0.70999997854232788))
			r30 = (r3 >= 0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r27)
			r27 = (r30 + r24)
			r30 = (r3 >= 0.11999999731779099)
			r24 = (r30 and 1.0 or 0.0)
			r30 = fma((-5.8333330021964311), r19, 0.69999998807907104)
			r32 = fma(0, r28, 1)
			r33 = fma(0, r28, 1)
			r34 = fma(0, r28, 1)
			r28 = fma((-1.7647057792307286), r29, 1)
			r35 = fma((-1.7647057792307286), r29, 1)
			r36 = fma((-1.7647057792307286), r29, 1)
			r29 = fma((-5.8333330021964311), r19, 0.69999998807907104)
			r37 = fma((-5.8333330021964311), r19, 0.69999998807907104)
			r19 = (r2 + r18)
			r38 = (r18 + r6)
			r39 = fma(r31, 0, 0)
			r40 = fma(r31, 0, 0)
			r41 = fma(r31, 0, 0)
			r42 = (r2 + r6)
			r43 = (0.0 - r31)
			r44 = fma(r24, r43, r31)
			r43 = (r1 * (-0.15200313166341733))
			r1 = (r17 < 0.0)
			r31 = (r1 and 1.0 or 0.0)
			r1 = fma(r19, 0.5, (-0.5))
			r19 = (r17 > 0.0)
			r17 = (r19 and 1.0 or 0.0)
			r19 = fma(r38, 0.5, (-0.5))
			r38 = fma(r42, 0.5, (-0.5))
			r42 = fma(r10, r44, r41)
			r10 = fma(r9, r44, r39)
			r9 = fma(r26, r44, r40)
			r26 = (0.0 + r22)
			K[18] = (0.0 + r16)
			r16 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r40 = A.InitRotateAttr[3]
			r44 = (0.0 - r31)
			r31 = (r44 + r17)
			r17 = exp2(r43)
			r43 = (r1 * 0)
			r1 = (r19 * 0)
			r19 = (r38 * 0)
			K[7] = (r26 + 9.99999997E-07)
			r26 = (K[18] * r12)
			r38 = (r3 >= 0.70999997854232788)
			r44 = (r38 and 1.0 or 0.0)
			r38 = fma(r43, 2.0, 0)
			r43 = fma(r1, 2.0, (-0.052359879016876221))
			r1 = fma(r19, 2.0, 0)
			r19 = (r3 >= 0.25)
			r39 = (r19 and 1.0 or 0.0)
			r19 = (r31 * 0)
			r31 = (r27 * 0)
			r27 = fma(r17, (-9.9999976158147774), 9.9999976158147774)
			r17 = (r23 * 0)
			r23 = (0.0 - r39)
			r41 = fma(r24, r23, r24)
			r24 = (K[7] * r13)
			r23 = (0.0 - r44)
			r45 = fma(r39, r23, r39)
			r39 = (r38 * r19)
			r23 = (r19 * r16)
			K[23] = (0.0 + r25)
			r25 = fma(r20, r41, r10)
			r10 = fma(r4, r41, r42)
			r42 = (r24 == r26)
			r26 = (r43 * r31)
			r24 = (r31 * r22)
			r31 = fma(r21, r41, r9)
			r21 = (r3 >= 0.87999999523162842)
			r9 = (r21 and 1.0 or 0.0)
			r21 = fma(r33, r45, r25)
			r33 = (r1 * r17)
			r25 = (r17 * r40)
			r17 = fma(r23, (-2.0), r16)
			r16 = fma(r24, (-2.0), r22)
			r22 = (r2 + (-0.5))
			r2 = fma(r32, r45, r10)
			r32 = fma(r34, r45, r31)
			r34 = (0.0 - r9)
			r31 = fma(r44, r34, r44)
			r44 = (K[23] * K[23])
			r34 = fma(r39, (-2.0), r38)
			r38 = fma(r26, (-2.0), r43)
			r43 = fma(r25, (-2.0), r40)
			r40 = fma(r22, 0, r17)
			r17 = fma(r28, r31, r2)
			r28 = fma(r35, r31, r21)
			r35 = A.ScaleAttr[2]
			r21 = fma(r36, r31, r32)
			r36 = fma(K[18], K[18], r44)
			r44 = (r3 >= 1)
			r3 = (r44 and 1.0 or 0.0)
			r44 = (r6 + (-0.5))
			r6 = (r18 + (-0.5))
			K[24] = fma(K[7], K[7], r36)
			r36 = r12
			r18 = r13
			if r42 then
				r32 = fma(r7, 0.0010000000474974513, r5)
				r8 = r32
			end
			r32 = (0.0 - r3)
			r5 = fma(r9, r32, r9)
			r9 = rsq(K[24])
			r32 = fma(r34, r27, r40)
			r34 = fma(r44, 0, r43)
			r43 = fma(r6, 0, r16)
			if r42 then
				r16 = fma(r14, 0.0010000000474974513, r12)
				r36 = r16
			end
			if r42 then
				r42 = fma(r15, 0.0010000000474974513, r13)
				r18 = r42
			end
			r42 = fma(r30, r5, r17)
			r30 = A.ScaleAttr[3]
			r17 = fma(r37, r5, r28)
			r28 = fma(r29, r5, r21)
			r5 = fma(r38, r27, r43)
			r38 = fma(r33, (-2.0), r1)
			K[20] = (K[7] * r9)
			K[19] = (K[18] * r9)
			K[22] = (K[23] * r9)
			r9 = fma(r3, 0, r42)
			r42 = fma(r3, 0, r28)
			r28 = fma(r38, r27, r34)
			r34 = (0.0 - r8)
			r27 = (K[20] * r34)
			r34 = (0.0 - r36)
			r38 = (K[19] * r34)
			r34 = fma(r3, 0, r17)
			r3 = (r11 * r9)
			r11 = (0.0 - r18)
			r9 = (K[22] * r11)
			r11 = (0.0 - r36)
			r36 = (0.0 - r27)
			r27 = fma(K[22], r11, r36)
			r11 = (0.0 - r18)
			r18 = (0.0 - r38)
			r38 = fma(K[20], r11, r18)
			r11 = cos(r28)
			r18 = (r34 * r35)
			r34 = (0.0 - r8)
			r8 = (0.0 - r9)
			r9 = fma(K[19], r34, r8)
			r34 = sin(r32)
			r8 = (r42 * r30)
			r42 = cos(r32)
			r32 = (r38 * r38)
			K[26] = (r18 * D[3][3])
			r18 = sin(r28)
			K[17] = (r8 * D[3][4])
			r8 = cos(r5)
			r28 = fma(r27, r27, r32)
			r32 = sin(r5)
			K[29] = (r3 * D[3][2])
			r3 = (r11 * r42)
			r5 = fma(r9, r9, r28)
			r28 = (r34 * r11)
			r30 = rsq(r5)
			r5 = (r18 * r34)
			r35 = (r18 * r42)
			r36 = (r18 * r8)
			r18 = (r34 * r8)
			r34 = (r11 * r8)
			r11 = fma(r32, r5, r3)
			r17 = (r42 * r8)
			r42 = (r36 * K[19])
			r8 = (0.0 - r35)
			r1 = fma(r32, r28, r8)
			r8 = (0.0 - r28)
			r28 = fma(r32, r35, r8)
			r8 = (r38 * r30)
			r38 = (r27 * r30)
			r27 = (r9 * r30)
			r30 = (r11 * K[22])
			r9 = (r11 * K[19])
			r35 = (r36 * K[22])
			r33 = (r11 * K[20])
			r11 = fma(r34, r38, r42)
			r42 = (K[19] * r27)
			r43 = fma(r32, r3, r5)
			r5 = (r36 * K[20])
			r36 = fma(r1, r8, r30)
			r30 = fma(r1, r38, r9)
			r9 = fma(r34, r8, r35)
			r35 = fma(r1, r27, r33)
			r1 = (K[20] * r8)
			r33 = (0.0 - r42)
			r42 = fma(K[20], r38, r33)
			r33 = fma(r34, r27, r5)
			r34 = (r28 * K[22])
			r5 = (K[22] * r38)
			r3 = (r28 * K[19])
			r21 = (0.0 - r1)
			r1 = fma(K[22], r27, r21)
			K[25] = fma(r18, r42, r36)
			r36 = (r28 * K[20])
			r28 = fma(r43, r8, r34)
			r34 = (0.0 - r5)
			r5 = fma(K[19], r8, r34)
			r8 = (0.0 - r42)
			K[8] = fma(r32, r8, r9)
			K[9] = fma(r18, r1, r30)
			r30 = fma(r43, r38, r3)
			K[11] = fma(r17, r42, r28)
			K[12] = fma(r18, r5, r35)
			r18 = (0.0 - r1)
			K[10] = fma(r32, r18, r11)
			r11 = fma(r43, r27, r36)
			r36 = (0.0 - r5)
			K[16] = fma(r32, r36, r33)
			K[28] = fma(r17, r1, r30)
			r1 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r33 = A.LocalPosAttr[3]
			K[21] = fma(r17, r5, r11)
			r5 = (r1 * D[6][1])
			K[27] = (r1 * D[4][1])
			r11 = (r1 * D[5][1])
			r1 = fma(r30, D[6][2], r5)
			r5 = fma(r30, D[4][2], K[27])
			r17 = fma(r30, D[5][2], r11)
			r11 = fma(r33, D[6][3], r1)
			r1 = fma(r33, D[4][3], r5)
			r5 = fma(r33, D[5][3], r17)
			K[13] = (r11 + D[6][4])
			K[15] = (r1 + D[4][4])
			K[14] = (r5 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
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
			r3 = 1
			r4 = 0
		else
			r5 = K[18]
			r6 = px
			r7 = py
			r8 = pz
			r9 = fma(0.5, 0.5, r7)
			r7 = fma(0.5, 0, r6)
			r6 = (K[29] * r7)
			r7 = (K[17] * r8)
			r8 = (K[26] * r9)
			r9 = (r8 * K[25])
			r10 = (r8 * K[9])
			r11 = fma(r6, K[8], r9)
			r9 = (r8 * K[12])
			r8 = fma(r6, K[10], r10)
			r10 = fma(r7, K[11], r11)
			r11 = fma(r6, K[16], r9)
			r9 = fma(r7, K[28], r8)
			r8 = (0.0 + r10)
			r10 = fma(r7, K[21], r11)
			r11 = (0.0 + r9)
			r9 = (r8 * r8)
			r7 = (0.0 + r10)
			r10 = fma(r11, r11, r9)
			r9 = fma(r7, r7, r10)
			r10 = sqrt(r9)
			r6 = (r10 > 0.0)
			r12 = (K[13] + r7)
			r13 = (K[15] + r8)
			r14 = (K[14] + r11)
			r15 = r10
			r10 = K[13]
			r16 = K[27]
			r17 = r13
			r18 = r14
			r19 = r12
			if r6 then
				r6 = (0.0 < D[2][4])
				r20 = sqrt(K[24])
				r21 = rsq(r9)
				if r6 then
					r15 = D[2][4]
				end
				r9 = (r20 > 0.0)
				r20 = r15
				if r6 then
					r22 = (1.0 / r15)
					r20 = r22
				end
				r22 = (r8 * r21)
				r8 = (r11 * r21)
				r11 = (r7 * r21)
				if r6 then
					r7 = (K[23] * r20)
					r10 = r7
				end
				r7 = r10
				if r6 then
					r10 = (K[18] * r20)
					r5 = r10
				end
				r10 = r5
				if r6 then
					r5 = (K[7] * r20)
					r16 = r5
				end
				r5 = r16
				if (not r6) then
					r6 = A.LocalVecAttr[1]
					r16 = A.LocalVecAttr[2]
					r20 = A.LocalVecAttr[3]
					r21 = A.ScaleAttr[4]
					r15 = (r6 * r6)
					r6 = fma(r16, r16, r15)
					r15 = fma(r20, r20, r6)
					r20 = sqrt(r15)
					r15 = (K[22] * r20)
					r6 = (K[19] * r20)
					r16 = (K[20] * r20)
					r20 = (r15 * r21)
					r15 = (r6 * r21)
					r6 = (r16 * r21)
					r7 = r20
					r10 = r15
					r5 = r6
				end
				if r9 then
					r9 = (K[22] * r22)
					r22 = (r7 * 0.20000000298023224)
					r7 = fma(K[19], r8, r9)
					r9 = (r10 * 0.20000000298023224)
					r10 = fma(K[20], r11, r7)
					r11 = (r5 * 0.20000000298023224)
					r5 = fma(r10, r22, r13)
					r13 = fma(r10, r9, r14)
					r9 = fma(r10, r11, r12)
					r17 = r5
					r18 = r13
					r19 = r9
				end
			end
			r9 = (r17 * W[0][1])
			r13 = (r17 * W[1][1])
			r5 = (r17 * W[2][1])
			r11 = (r17 * W[9][1])
			r10 = fma(r18, W[0][2], r9)
			r9 = fma(r18, W[1][2], r13)
			r13 = fma(r18, W[2][2], r5)
			r5 = (r17 * W[3][1])
			r12 = fma(r18, W[9][2], r11)
			r11 = fma(r19, W[0][3], r10)
			r10 = fma(r19, W[1][3], r9)
			r9 = fma(r19, W[2][3], r13)
			r13 = fma(r18, W[3][2], r5)
			r5 = fma(r19, W[9][3], r12)
			r12 = (r11 + W[0][4])
			r11 = (r10 + W[1][4])
			r10 = (r9 + W[2][4])
			r9 = fma(r19, W[3][3], r13)
			r13 = (r5 + W[9][4])
			r5 = (r12 * W[7][1])
			r14 = (r12 * W[6][1])
			r12 = (r10 + 0.10000000149011612)
			r10 = (r9 + W[3][4])
			r9 = fma(r11, W[7][2], r5)
			r5 = fma(r11, W[6][2], r14)
			r14 = (r17 * W[11][1])
			r11 = (r17 * W[8][1])
			r17 = fma(r12, W[7][3], r9)
			r9 = fma(r12, W[6][3], r5)
			r5 = fma(r18, W[11][2], r14)
			r14 = fma(r18, W[8][2], r11)
			r11 = fma(r10, W[7][4], r17)
			r17 = fma(r10, W[6][4], r9)
			r9 = (1.0 / r11)
			r11 = fma(r19, W[11][3], r5)
			r5 = fma(r19, W[8][3], r14)
			r14 = (r11 + W[11][4])
			r11 = (r17 * r9)
			r17 = (r5 + W[8][4])
			r5 = (r11 * r14)
			r2 = r17
			r4 = r13
			r1 = r5
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

