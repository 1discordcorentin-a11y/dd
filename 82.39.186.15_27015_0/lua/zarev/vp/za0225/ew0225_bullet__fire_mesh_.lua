-- oink.industries
-- lua source: lua/zarev/vp/za0225/ew0225_bullet__fire_mesh_.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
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
			K[29] = r12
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
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[31] = r6
			else
				K[31] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[27] = r9
			else
				K[27] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[29] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[22] = 0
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
			r10 = (r3 + 0)
			r6 = (r9 < 0.0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.11999999731779099))
			r14 = fma(r10, 3.4999999689559136, 0)
			r15 = (r9 > 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = fma(r10, 0, 0.5)
			r16 = fma(r10, 3.4999999689559136, 0)
			r10 = (r3 + (-0.37999999523162842))
			r17 = fma(3.500000465661298, r6, 0.41999998688697815)
			r18 = fma(22.000000372529041, r6, 0.5)
			r19 = fma(3.500000465661298, r6, 0.41999998688697815)
			r6 = (0.0 - r13)
			r13 = (r6 + r9)
			r9 = (r2 * 2.0)
			r6 = floor(r9)
			r9 = (r3 + (-0.15999999642372131))
			r20 = fma(4.8666675673592197, r10, 0.73000001907348633)
			r21 = fma(2.7333327505322695, r10, 2.190000057220459)
			r22 = fma(4.8666675673592197, r10, 0.73000001907348633)
			r10 = (r11 * 2.0)
			r23 = floor(r10)
			r10 = fma(0.77272735277483329, r9, 0.56000000238418579)
			r24 = fma(3.6818184835359098, r9, 1.3799999952316284)
			r25 = fma(0.77272735277483329, r9, 0.56000000238418579)
			r9 = (r3 + (-0.52999997138977051))
			r26 = (r3 + (-0.5899999737739563))
			r27 = (r6 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(14.666664017571449, r9, 1.4600000381469727)
			r29 = fma(1.1558333573407586, r9, 2.5999999046325684)
			r30 = fma(14.666664017571449, r9, 1.4600000381469727)
			r9 = fma(r26, 5.5555553347976208, 2.3399999141693115)
			r31 = fma(r26, 0.77061120256008564, 2.6693499088287354)
			r32 = fma(r26, 5.5555553347976208, 2.3399999141693115)
			r26 = (r3 + (-0.76999998092651367))
			r33 = (r6 > 0.0)
			r6 = (r33 and 1.0 or 0.0)
			r33 = (r12 * 0)
			r12 = (r23 < 0.0)
			r34 = (r12 and 1.0 or 0.0)
			r12 = fma(2.3913049788014806, r26, 3.3399999141693115)
			r35 = (r23 > 0.0)
			r23 = (r35 and 1.0 or 0.0)
			r35 = fma(0.83452197078854351, r26, 2.8080599308013916)
			r36 = (r3 >= 0)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(2.3913049788014806, r26, 3.3399999141693115)
			r26 = (0.0 - r28)
			r28 = (r26 + r6)
			r6 = (r3 >= 0.11999999731779099)
			r26 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r34)
			r34 = (r6 + r23)
			r6 = fma(r37, (-0.5), 0.5)
			r23 = (r1 * (-0.029146317580716615))
			r38 = (r28 * 0)
			r28 = fma(r37, 0, 0)
			r39 = (0.0 - r26)
			r40 = fma(r37, r39, r37)
			r39 = fma(r37, 0, 0)
			r37 = (r5 * 0)
			r5 = fma(r14, r40, r28)
			r14 = exp2(r23)
			r23 = (r3 >= 0.15999999642372131)
			r28 = (r23 and 1.0 or 0.0)
			r23 = (r7 * 0)
			r7 = fma(r16, r40, r39)
			r16 = fma(r33, 2.0, 0)
			r33 = fma(r15, r40, r6)
			r40 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r6 = A.InitRotateAttr[3]
			r39 = (r13 * 0)
			r13 = (0.0 - r28)
			r41 = fma(r26, r13, r26)
			r13 = (r3 >= 0.37999999523162842)
			r26 = (r13 and 1.0 or 0.0)
			r13 = fma(r37, 2.0, 0)
			r37 = fma(r23, 2.0, 0.01745329238474369)
			r23 = (r34 * 0)
			r34 = fma(r14, (-50.000047683761295), 50.000047683761295)
			r14 = fma(r17, r41, r5)
			r5 = (0.0 - r26)
			r17 = fma(r28, r5, r28)
			r28 = fma(r18, r41, r33)
			r18 = (r16 * r38)
			r33 = fma(r19, r41, r7)
			r19 = (r13 * r23)
			r7 = fma(r10, r17, r14)
			r10 = fma(r24, r17, r28)
			r24 = (r1 + D[2][4])
			r1 = (r3 >= 0.52999997138977051)
			r28 = (r1 and 1.0 or 0.0)
			r1 = fma(r18, (-2.0), r16)
			r16 = fma(r25, r17, r33)
			r25 = fma(r19, (-2.0), r13)
			r13 = (r37 * r39)
			r19 = (r39 * r6)
			r39 = (0.0 - r28)
			r17 = fma(r26, r39, r26)
			r26 = (r38 * r40)
			r38 = (r23 * r15)
			r23 = fma(r13, (-2.0), r37)
			r37 = fma(r19, (-2.0), r6)
			r6 = fma(r20, r17, r7)
			r20 = (r3 >= 0.5899999737739563)
			r7 = (r20 and 1.0 or 0.0)
			r20 = fma(r21, r17, r10)
			r21 = fma(r22, r17, r16)
			r22 = fma(r26, (-2.0), r40)
			r40 = fma(r38, (-2.0), r15)
			r15 = (0.0 - r7)
			r38 = fma(r28, r15, r28)
			r15 = (r3 >= 0.76999998092651367)
			r28 = (r15 and 1.0 or 0.0)
			r15 = (r11 + (-0.5))
			r11 = ((-1/0) * r24)
			r26 = exp2(r11)
			r11 = fma((-0), r26, 0)
			r26 = (0.0 - r11)
			r11 = (r26 + r24)
			r26 = (r11 * 1)
			r11 = (r26 * 0)
			r26 = (r11 * 0)
			r16 = (r11 * (-1))
			r17 = (r11 * 0)
			r11 = ((-1/0) * r24)
			r24 = exp2(r11)
			r11 = fma(r24, (-1), 1)
			r24 = fma(r15, 1.5707963705062866, r37)
			r15 = A.LocalVecAttr[1]
			r37 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r19 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (0.0 - r28)
			r13 = fma(r7, r2, r7)
			r7 = A.ScaleAttr[2]
			r2 = fma(r29, r38, r20)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = fma(r19, 0.034906584769487381, r22)
			r22 = fma(r4, 0, r40)
			r40 = fma(r27, r38, r6)
			r27 = fma(r30, r38, r21)
			r30 = A.ScaleAttr[3]
			r38 = fma(r31, r13, r2)
			r2 = (0.0 - r3)
			r31 = fma(r28, r2, r28)
			r28 = fma(r23, r34, r24)
			r24 = fma(r1, r34, r29)
			r1 = fma(r25, r34, r22)
			r34 = fma(r9, r13, r40)
			r9 = A.ScaleAttr[4]
			r40 = fma(r32, r13, r27)
			r13 = fma(r35, r31, r38)
			r35 = sin(r28)
			r38 = fma(r12, r31, r34)
			r34 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r32 = fma(r3, 3, r13)
			r13 = cos(r28)
			r28 = fma(r36, r31, r40)
			r40 = sin(r24)
			r31 = cos(r24)
			r24 = fma(r11, r15, r26)
			r15 = sin(r1)
			r26 = fma(r3, 3.8900001049041748, r38)
			r38 = cos(r1)
			r1 = (r32 * r7)
			r7 = fma(r3, 3.8900001049041748, r28)
			r28 = fma(r11, r37, r16)
			r37 = fma(r11, r10, r17)
			r10 = (r8 * r26)
			K[9] = (r1 * D[3][3])
			r1 = (r7 * r30)
			r7 = (r40 * r13)
			r30 = (r35 * r31)
			r26 = (r35 * r40)
			r8 = (r13 * r31)
			K[12] = (r10 * D[3][2])
			K[14] = (r1 * D[3][4])
			r1 = (0.0 - r30)
			K[16] = fma(r15, r7, r1)
			K[15] = (r38 * r13)
			K[18] = fma(r15, r26, r8)
			K[17] = fma(r15, r8, r26)
			K[20] = (r38 * r40)
			K[21] = (r38 * r35)
			r35 = fma(r24, r9, r34)
			r34 = (0.0 - r7)
			K[28] = fma(r15, r30, r34)
			r34 = fma(r28, r9, r12)
			r28 = fma(r37, r9, r27)
			r9 = (r35 * D[4][1])
			K[32] = (r38 * r31)
			K[30] = (0.0 - r15)
			r15 = (r35 * D[6][1])
			r38 = (r35 * D[5][1])
			r35 = fma(r34, D[4][2], r9)
			r9 = fma(r34, D[5][2], r38)
			r38 = fma(r28, D[4][3], r35)
			r35 = fma(r34, D[6][2], r15)
			r34 = fma(r28, D[5][3], r9)
			K[13] = (r38 + D[4][4])
			r38 = fma(r28, D[6][3], r35)
			K[23] = (r34 + D[5][4])
			r34 = (K[13] * W[11][1])
			r28 = (K[13] * W[10][1])
			K[19] = (r38 + D[6][4])
			r38 = fma(K[23], W[11][2], r34)
			r34 = fma(K[23], W[10][2], r28)
			r28 = fma(K[19], W[11][3], r38)
			r38 = fma(K[19], W[10][3], r34)
			r34 = (r28 + W[11][4])
			r28 = (r38 + W[10][4])
			r38 = fma(0.0, r28, r34)
			r35 = fma(0.0, r34, r28)
			r28 = (1.0 / r38)
			r38 = (r35 * 0)
			r34 = (0.0 - r28)
			r9 = fma(r38, r34, 0)
			r38 = (0.0 - r9)
			r9 = (r35 + r38)
			r35 = (r28 * r9)
			r28 = (0.0 - W[18][2])
			r9 = fma(r35, W[18][4], r28)
			r35 = (1.0 / r9)
			r9 = (0.0 - W[18][3])
			r28 = fma(r35, r9, (-2.5))
			r35 = (r28 * 0.10526315789473684)
			r28 = clamp(r35, 0.0, 1.0)
			K[24] = (r28 <= 0.0)
			if (not K[24]) then
			else
				K[26] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r8 = fma(0.5, (-0.10000000149011612), r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[9] * r5)
			r5 = (K[12] * r8)
			r8 = (K[14] * r7)
			r7 = (r6 * K[16])
			r9 = (r6 * K[18])
			r10 = fma(r5, K[15], r7)
			r7 = (r6 * K[20])
			r11 = fma(r5, K[21], r9)
			r9 = fma(K[17], r8, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[30], r7)
			r7 = fma(K[28], r8, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r5, r10)
			r5 = (0.0 + r7)
			r7 = fma(K[32], r8, r6)
			r6 = (r11 * K[31])
			r10 = fma(0.0, r8, r9)
			r8 = (r11 * K[8])
			r9 = (0.0 + r7)
			r7 = fma(r5, K[25], r6)
			r6 = (r11 * K[29])
			r11 = fma(r5, K[7], r8)
			r8 = fma(r9, K[22], r7)
			r7 = (r10 + 1.0)
			r10 = fma(r5, K[11], r6)
			r6 = fma(r9, K[27], r11)
			r11 = fma(K[13], r7, r8)
			r8 = fma(r9, K[10], r10)
			r10 = fma(K[23], r7, r6)
			r6 = (r11 * W[0][1])
			r9 = (r11 * W[1][1])
			r5 = fma(K[19], r7, r8)
			r7 = (r11 * W[2][1])
			r8 = fma(r10, W[0][2], r6)
			r6 = fma(r10, W[1][2], r9)
			r9 = (r11 * W[3][1])
			r12 = fma(r10, W[2][2], r7)
			r7 = fma(r5, W[0][3], r8)
			r8 = fma(r5, W[1][3], r6)
			r6 = fma(r10, W[3][2], r9)
			r9 = fma(r5, W[2][3], r12)
			r12 = (r7 + W[0][4])
			r7 = (r8 + W[1][4])
			r8 = (r9 + W[2][4])
			r9 = (r12 * W[7][1])
			r13 = fma(r5, W[3][3], r6)
			r6 = (r12 * W[6][1])
			r12 = fma(K[12], 0, r8)
			r8 = fma(r7, W[7][2], r9)
			r9 = (r13 + W[3][4])
			r13 = fma(r7, W[6][2], r6)
			r6 = (r11 * W[11][1])
			r7 = fma(r12, W[7][3], r8)
			r8 = fma(r12, W[6][3], r13)
			r12 = fma(r10, W[11][2], r6)
			r6 = (r11 * W[9][1])
			r13 = fma(r9, W[7][4], r7)
			r7 = (r11 * W[8][1])
			r11 = (1.0 / r13)
			r13 = fma(r9, W[6][4], r8)
			r9 = fma(r5, W[11][3], r12)
			r12 = fma(r10, W[9][2], r6)
			r6 = fma(r10, W[8][2], r7)
			r7 = (r9 + W[11][4])
			r9 = fma(r5, W[9][3], r12)
			r12 = fma(r5, W[8][3], r6)
			r6 = (r13 * r11)
			r13 = (r9 + W[9][4])
			r9 = (r12 + W[8][4])
			r12 = (r6 * r7)
			r3 = r9
			r2 = r13
			r1 = r12
			r4 = r7
			if (not K[24]) then
			else
				r1 = K[26]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

