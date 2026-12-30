-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_charge__glow_stone.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44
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
			r8 = A.ScaleAttr[4]
			r9 = (r4 * 2.0)
			r10 = (r3 + 0)
			r11 = floor(r9)
			r9 = (r5 * 2.0)
			r12 = floor(r9)
			r9 = fma(r10, 4, 0)
			r13 = (r2 * 2.0)
			r14 = floor(r13)
			r13 = (r11 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.75))
			r16 = (r12 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r12 < 0.0)
			r12 = (r16 and 1.0 or 0.0)
			r16 = fma(r10, 4, 0)
			r10 = (r11 < 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = fma((-1.2142859575700036), r13, 1)
			r18 = fma((-1.2142859575700036), r13, 1)
			r13 = (r4 + r5)
			r19 = (0.0 - r12)
			r12 = (r17 + r19)
			r19 = (r5 + r2)
			r17 = (r14 > 0.0)
			r20 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.88999998569488525))
			r21 = (r14 < 0.0)
			r14 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.95999997854232788))
			r22 = (r4 + r2)
			r23 = fma(r13, 0.5, (-0.5))
			r13 = (0.0 - r11)
			r11 = (r15 + r13)
			r15 = (0.0 - r14)
			r14 = (r20 + r15)
			r15 = fma(r19, 0.5, (-0.5))
			r19 = fma((-14.749991431836909), r21, 0.5899999737739563)
			r20 = fma((-14.749991431836909), r21, 0.5899999737739563)
			r21 = (r3 >= 0)
			r13 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.25))
			r24 = fma((-3.4285719151400067), r17, 0.82999998331069946)
			r25 = fma((-3.4285719151400067), r17, 0.82999998331069946)
			r17 = (r3 >= 0.25)
			r26 = (r17 and 1.0 or 0.0)
			r17 = fma(r22, 0.5, (-0.5))
			r22 = (r23 * 0)
			r23 = (r15 * 0)
			r15 = fma(r13, 0, 0)
			r27 = fma(r13, 0, 0)
			r28 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = fma(0, r21, 1)
			r32 = fma(0, r21, 1)
			r21 = (0.0 - r26)
			r33 = fma(r13, r21, r13)
			r13 = (r3 >= 0.75)
			r21 = (r13 and 1.0 or 0.0)
			r13 = (r17 * 0)
			r17 = (r12 * 1)
			r12 = (r3 >= 0.88999998569488525)
			r34 = (r12 and 1.0 or 0.0)
			r12 = fma(r9, r33, r15)
			r9 = (0.0 - r21)
			r15 = fma(r26, r9, r26)
			r26 = fma(r22, 2.0, 0)
			r22 = fma(r23, 2.0, 0)
			r23 = fma(r16, r33, r27)
			r27 = (r14 * 0)
			r14 = fma(r13, 2.0, 0)
			r13 = fma(r31, r15, r12)
			r31 = (0.0 - r34)
			r12 = fma(r21, r31, r21)
			r31 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r16 = (r11 * 1)
			r11 = fma(r32, r15, r23)
			r23 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r9 = (r26 * r17)
			r35 = A.EmtMat2Attr[1]
			r36 = A.EmtMat2Attr[2]
			r37 = A.EmtMat2Attr[3]
			r38 = (r22 * r27)
			r39 = fma(r10, r12, r13)
			r13 = fma(r18, r12, r11)
			r11 = A.EmtMat1Attr[1]
			r18 = A.EmtMat1Attr[2]
			r12 = A.EmtMat1Attr[3]
			r10 = (r14 * r16)
			r40 = fma(r9, (-2.0), r26)
			r26 = (r1 + D[2][4])
			r9 = fma(r38, (-2.0), r22)
			r22 = A.EmtMat0Attr[1]
			r38 = A.EmtMat0Attr[2]
			r41 = A.EmtMat0Attr[3]
			r42 = (r3 >= 0.95999997854232788)
			r43 = (r42 and 1.0 or 0.0)
			r42 = (r17 * r28)
			r17 = fma(r10, (-2.0), r14)
			r14 = (r27 * r29)
			r27 = (r16 * r30)
			r16 = (r26 * r26)
			r10 = (0.0 - r43)
			r44 = fma(r34, r10, r34)
			r10 = fma(r42, (-2.0), r28)
			r42 = (r3 >= 1)
			r3 = (r42 and 1.0 or 0.0)
			r42 = fma(r14, (-2.0), r29)
			r29 = fma(r27, (-2.0), r30)
			r30 = (r16 * 0)
			r16 = fma(r25, r44, r13)
			r13 = fma(r24, r44, r39)
			r24 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r30 * 0.5)
			r44 = (r5 * (-1))
			r5 = (r30 * 0.5)
			r39 = (r5 * 0)
			r5 = (r30 * 0.5)
			r30 = (r5 * 0)
			r5 = fma(r26, r31, r30)
			r30 = fma(r26, r21, r44)
			r44 = (0.0 - r3)
			r21 = fma(r43, r44, r43)
			r43 = fma(r26, r33, r39)
			r33 = fma(r24, 6.2831840515136719, r29)
			r24 = fma(r2, 0, r10)
			r10 = fma(r5, r8, r23)
			r23 = fma(r30, r8, r15)
			r30 = fma(r20, r21, r16)
			r16 = fma(r4, 0, r42)
			r42 = fma(r19, r21, r13)
			r13 = fma(r43, r8, r32)
			r8 = (r10 * r22)
			r22 = (r10 * r35)
			r35 = fma(r3, 0, r30)
			r30 = fma(r17, r1, r33)
			r17 = fma(r40, r1, r24)
			r24 = fma(r9, r1, r16)
			r1 = fma(r23, r38, r8)
			r38 = (r10 * r11)
			r10 = fma(r3, 0, r42)
			r3 = fma(r23, r36, r22)
			r22 = (r35 * r7)
			r7 = fma(r13, r41, r1)
			r1 = cos(r17)
			r41 = sin(r17)
			r17 = fma(r23, r18, r38)
			r23 = sin(r24)
			r18 = cos(r24)
			r24 = (r6 * r10)
			r10 = cos(r30)
			r6 = fma(r13, r37, r3)
			r3 = sin(r30)
			K[8] = (r7 + D[4][4])
			K[17] = (r22 * D[3][3])
			r22 = fma(r13, r12, r17)
			K[11] = (r24 * D[3][2])
			K[10] = (r6 + D[6][4])
			r6 = (0.0 - W[17][1])
			r24 = (K[8] + r6)
			r6 = (r1 * r23)
			K[9] = (r22 + D[5][4])
			K[13] = (r10 * r1)
			r22 = (r1 * r18)
			r1 = (r24 * r24)
			r24 = (r41 * r23)
			K[15] = (r10 * r18)
			K[14] = (0.0 - r3)
			r23 = (0.0 - W[17][2])
			r13 = (K[9] + r23)
			r23 = (r41 * r18)
			K[18] = (r10 * r41)
			K[12] = fma(r3, r22, r24)
			r24 = fma(r13, r13, r1)
			r13 = (0.0 - W[17][3])
			r1 = (K[10] + r13)
			r13 = (0.0 - r6)
			K[7] = fma(r3, r23, r13)
			r13 = fma(r1, r1, r24)
			r1 = sqrt(r13)
			r13 = mn(r1, 2)
			K[16] = (r13 * 0.5)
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[17] * r8)
			r8 = (K[11] * r5)
			r5 = (r9 * K[14])
			r7 = (r9 * K[13])
			r6 = fma(r8, K[15], r5)
			r5 = (r9 * K[18])
			r9 = fma(r8, K[12], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[7], r5)
			r8 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r5 = (r7 * W[13][1])
			r10 = (r7 * W[14][1])
			r7 = (0.0 + r6)
			r6 = fma(r8, W[12][2], r9)
			r9 = fma(r8, W[13][2], r5)
			r5 = fma(r8, W[14][2], r10)
			r8 = fma(r7, W[12][3], r6)
			r6 = fma(r7, W[13][3], r9)
			r9 = fma(r7, W[14][3], r5)
			r5 = (r8 + W[12][4])
			r8 = (r6 + W[13][4])
			r6 = fma(r5, K[16], K[8])
			r5 = (r9 + W[14][4])
			r9 = fma(r8, K[16], K[9])
			r8 = (r6 * W[0][1])
			r7 = fma(r5, K[16], K[10])
			r5 = (r6 * W[1][1])
			r10 = (r6 * W[2][1])
			r11 = (r6 * W[9][1])
			r12 = (r6 * W[8][1])
			r13 = fma(r9, W[0][2], r8)
			r8 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r10)
			r10 = (r6 * W[3][1])
			r14 = fma(r9, W[8][2], r12)
			r12 = fma(r7, W[0][3], r13)
			r13 = fma(r7, W[1][3], r8)
			r8 = fma(r7, W[2][3], r5)
			r5 = fma(r9, W[3][2], r10)
			r10 = fma(r7, W[8][3], r14)
			r14 = (r12 + W[0][4])
			r12 = (r13 + W[1][4])
			r13 = (r8 + W[2][4])
			r8 = fma(r7, W[3][3], r5)
			r5 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r13 + 0.10000000149011612)
			r13 = (r8 + W[3][4])
			r8 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r15)
			r15 = (r6 * W[11][1])
			r6 = fma(r9, W[9][2], r11)
			r11 = fma(r14, W[7][3], r8)
			r8 = fma(r14, W[6][3], r5)
			r5 = fma(r9, W[11][2], r15)
			r15 = fma(r7, W[9][3], r6)
			r6 = fma(r13, W[7][4], r11)
			r11 = fma(r13, W[6][4], r8)
			r8 = (1.0 / r6)
			r6 = (r15 + W[9][4])
			r15 = fma(r7, W[11][3], r5)
			r7 = (r10 + W[8][4])
			r10 = (r15 + W[11][4])
			r15 = (r11 * r8)
			r8 = (r10 * r15)
			r3 = r7
			r4 = r6
			r1 = r8
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

