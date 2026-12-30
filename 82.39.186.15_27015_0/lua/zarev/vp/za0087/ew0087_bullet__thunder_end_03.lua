-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__thunder_end_03.lua
local H = ...
local abs = H.abs
local bnot = H.bnot
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local tobit = H.tobit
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
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			r12 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r14 = A.EmtMat0Attr[3]
			r15 = A.EmtMat0Attr[4]
			r16 = A.EmtMat1Attr[1]
			r17 = A.EmtMat1Attr[2]
			r18 = A.EmtMat1Attr[3]
			r19 = A.EmtMat1Attr[4]
			r20 = A.RandomAttr[2]
			r21 = A.RandomAttr[3]
			r22 = (r4 * 2.0)
			r23 = (r5 * r8)
			r8 = floor(r22)
			r22 = (r5 * r12)
			r12 = fma(r2, r9, r23)
			r23 = (r5 * r16)
			r16 = fma(r2, r13, r22)
			r22 = (r8 < 0.0)
			r13 = (r22 and 1.0 or 0.0)
			r22 = fma(r7, r10, r12)
			r12 = (r8 > 0.0)
			r8 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r10 = (r20 * 2.0)
			r5 = floor(r10)
			r10 = fma(r7, r14, r16)
			r16 = (r21 * 2.0)
			r14 = (r3 + (-0.68000000715255737))
			r9 = floor(r16)
			r16 = (0.0 - r13)
			r13 = (r16 + r8)
			r16 = (r3 + (-0.33000001311302185))
			r8 = fma(0.66666636563311921, r12, 1.8799999952316284)
			r24 = fma(0, r12, 0.99000000953674316)
			r25 = fma(0.66666636563311921, r12, 1.8799999952316284)
			r12 = fma(1.7499998603016107, r14, 2.4300000667572021)
			r26 = fma(0, r14, 0.99000000953674316)
			r27 = fma(1.7499998603016107, r14, 2.4300000667572021)
			K[18] = (r22 + r11)
			r11 = (r5 < 0.0)
			r22 = (r11 and 1.0 or 0.0)
			r11 = fma(0.94285762212715185, r16, 2.0999999046325684)
			r14 = (r5 > 0.0)
			r5 = (r14 and 1.0 or 0.0)
			r14 = fma(0, r16, 0.99000000953674316)
			r28 = (r9 < 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(0.94285762212715185, r16, 2.0999999046325684)
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			K[17] = (r10 + r15)
			r15 = (0.0 - r22)
			r22 = (r15 + r5)
			r5 = (r3 >= 0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r29)
			r29 = (r5 + r9)
			r5 = (r1 * (-0.074000599547213899))
			r1 = (r20 + r21)
			r9 = (r4 + r21)
			r10 = fma(r15, (-0.99000000953674316), 0.99000000953674316)
			r16 = (r4 + r20)
			r30 = (0.0 - K[17])
			r31 = (r30 + W[17][1])
			r30 = fma(r1, 0.5, (-0.5))
			r1 = fma(r16, 0.5, (-0.5))
			r16 = fma(r9, 0.5, (-0.5))
			r9 = abs(r31)
			r32 = (r9 == 0.0)
			r9 = (r1 * 0)
			r1 = (r30 * 0)
			r30 = (r16 * 0)
			r16 = A.InitRotateAttr[1]
			r33 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = (0.0 - K[18])
			r36 = (r35 + W[17][3])
			r35 = exp2(r5)
			r5 = (r3 >= 0.33000001311302185)
			r37 = (r5 and 1.0 or 0.0)
			r5 = r27
			r38 = fma(r15, (-1.8799999952316284), 1.8799999952316284)
			r39 = fma(r15, (-1.8799999952316284), 1.8799999952316284)
			r40 = fma(r9, 2.0, 0)
			r9 = fma(r1, 2.0, 0)
			r1 = fma(r30, 2.0, 0)
			r30 = (0.0 - r15)
			r41 = fma(r37, r30, r15)
			r30 = (r3 >= 0.68000000715255737)
			r15 = (r30 and 1.0 or 0.0)
			r30 = (r22 * 0)
			r22 = abs(r36)
			r42 = (r22 == 0.0)
			r22 = (r42 and r32)
			r42 = (r29 * 0)
			r29 = A.ScaleAttr[2]
			r43 = (r3 >= 1)
			r3 = (r43 and 1.0 or 0.0)
			r43 = fma(r8, r41, r39)
			r39 = (0.0 - r15)
			r8 = fma(r37, r39, r37)
			r37 = ((r22 and tobit(-1) or 0))
			r39 = r3
			r44 = fma(r24, r41, r10)
			r10 = fma(r25, r41, r38)
			r38 = A.ScaleAttr[3]
			r41 = fma(r35, (-19.999995231629555), 19.999995231629555)
			r35 = (0.0 - r3)
			r25 = fma(r15, r35, r15)
			r35 = fma(r11, r8, r43)
			r11 = (r13 * 0)
			r13 = fma(r14, r8, r44)
			r44 = fma(r28, r8, r10)
			if r22 then
				r8 = (0.0 - K[18])
				r10 = (0.0 - W[17][3])
				r28 = (r8 < r10)
				r10 = ((r28 and tobit(-1) or 0))
			else
				r10 = 0
			end
			r28 = (r30 * r16)
			r8 = fma(r12, r25, r35)
			r35 = (r42 * r33)
			r12 = (r11 * r34)
			r14 = fma(r26, r25, r13)
			r26 = fma(r27, r25, r44)
			r44 = fma(r28, (-2.0), r16)
			r28 = (r4 + (-0.5))
			r4 = fma(r35, (-2.0), r33)
			r35 = fma(r12, (-2.0), r34)
			r34 = (r1 * r11)
			r11 = (0.0 - K[17])
			r12 = (0.0 - W[17][1])
			r33 = (r11 > r12)
			r11 = (r33 and r22)
			r33 = (r20 + (-0.5))
			r20 = f2i(r28)
			if r22 then
				r12 = bnot(r10)
				r10 = (((r12 ~= 0)) and 0.0 or 3.1415927410125732)
				r5 = r10
			end
			r10 = fma(r28, 0, r44)
			r28 = abs(r36)
			r44 = (r28 == 0.0)
			r28 = (((r44 and tobit(-1) or 0)) == 0)
			r12 = (((r44 and tobit(-1) or 0)) < 0)
			r44 = (r40 * r30)
			r30 = (r9 * r42)
			r42 = (r21 + (-0.5))
			r21 = f2i(r5)
			if r22 then
				r16 = (0.0 - r5)
				r5 = (r16 + (-0.0))
				r20 = f2i(r5)
			end
			r5 = fma(r34, (-2.0), r1)
			r34 = fma(r3, 2.9900000095367432, r8)
			r8 = fma(r44, (-2.0), r40)
			r40 = fma(r30, (-2.0), r9)
			r30 = fma(r33, 0, r4)
			r4 = fma(r42, 0, r35)
			r42 = fma(r3, 0.99000000953674316, r14)
			r14 = fma(r3, 2.9900000095367432, r26)
			r3 = f2i(r34)
			if r11 then
				r21 = r20
			end
			r20 = (r6 * r34)
			r34 = fma(r8, r41, r10)
			r10 = fma(r40, r41, r30)
			r40 = fma(r5, r41, r4)
			r5 = (r42 * r29)
			r42 = (r14 * r38)
			if r22 then
				r3 = r21
			end
			r21 = (not r28)
			r28 = (r12 or r21)
			r21 = (r32 and r28)
			r32 = r3
			r28 = i2f(r3)
			if (not r21) then
				r21 = abs(r31)
				r3 = (r21 == i2f(2139095040))
				r21 = abs(r36)
				r12 = (r21 == i2f(2139095040))
				r21 = (((r12 and tobit(-1) or 0)) == 0)
				r22 = (((r12 and tobit(-1) or 0)) < 0)
				r12 = abs(r36)
				r14 = (r12 == i2f(2139095040))
				r12 = (r14 and r3)
				if r12 then
					r14 = (0.0 - K[18])
					r38 = (0.0 - W[17][3])
					r29 = (r14 < r38)
					r37 = ((r29 and tobit(-1) or 0))
				end
				if r12 then
					r32 = 1061752795
				end
				r29 = (0.0 - K[17])
				r14 = (0.0 - W[17][1])
				r38 = (r29 > r14)
				r29 = (r38 and r12)
				r38 = i2f(r32)
				if r12 then
					r14 = bnot(r37)
					r37 = (((r14 ~= 0)) and i2f(r32) or 2.356194496154785)
					r38 = r37
				end
				r37 = r38
				if r12 then
					r12 = (0.0 - r38)
					r38 = (r12 + (-0.0))
					r39 = r38
				end
				if r29 then
					r37 = r39
				end
				r39 = (not r21)
				r21 = (r22 or r39)
				r39 = (r3 and r21)
				r28 = r37
				if (not r39) then
					r39 = abs(r31)
					r37 = abs(r36)
					r3 = mx(r39, r37)
					r37 = abs(r31)
					r39 = abs(r36)
					r21 = mn(r37, r39)
					r37 = (0.0 - K[18])
					r39 = (0.0 - W[17][3])
					r22 = (r37 < r39)
					r37 = (r3 >= 16.0)
					r39 = r3
					r29 = r21
					if r37 then
						r38 = (r3 * 0.0625)
						r39 = r38
					end
					if r37 then
						r37 = (r21 * 0.0625)
						r29 = r37
					end
					r37 = (1.0 / r39)
					r39 = abs(r31)
					r31 = abs(r36)
					r36 = (r39 > r31)
					r31 = (r37 * r29)
					r37 = (r31 * r31)
					r29 = (r37 + 11.3353882)
					r39 = fma(r37, (-0.8233629465103149), (-5.67486715))
					r21 = fma(r37, r29, 28.84246826171875)
					r29 = fma(r37, r39, (-6.565555095672607))
					r39 = fma(r37, r21, 19.696670532226562)
					r21 = (r37 * r29)
					r29 = (1.0 / r39)
					r39 = (r31 * r21)
					r21 = fma(r39, r29, r31)
					r31 = r21
					if r36 then
						r36 = (0.0 - r21)
						r21 = (r36 + 1.57079637)
						r31 = r21
					end
					r21 = (0.0 - K[17])
					r36 = (0.0 - W[17][1])
					r29 = (r21 > r36)
					r21 = r31
					if r22 then
						r22 = (0.0 - r31)
						r31 = (r22 + 3.14159274)
						r21 = r31
					end
					r28 = r21
					if r29 then
						r29 = (0.0 - r21)
						r21 = (r29 + (-0.0))
						r28 = r21
					end
				end
			end
			r21 = (0.0 - r28)
			r28 = (r10 + r21)
			K[21] = (r5 * D[3][3])
			r5 = cos(r40)
			K[15] = sin(r40)
			K[8] = (r42 * D[3][4])
			r42 = cos(r34)
			r40 = sin(r34)
			K[11] = (r20 * D[3][2])
			r20 = cos(r28)
			r34 = sin(r28)
			r28 = fma(r2, r17, r23)
			K[13] = (r5 * r42)
			K[14] = (r5 * r40)
			r17 = (r42 * r20)
			r23 = (r40 * r34)
			K[9] = (r5 * r20)
			r2 = (r42 * r34)
			r42 = (r40 * r20)
			K[20] = (r5 * r34)
			K[7] = fma(K[15], r17, r23)
			r5 = fma(r7, r18, r28)
			r7 = (0.0 - r2)
			K[19] = fma(K[15], r42, r7)
			r7 = (0.0 - r42)
			K[10] = fma(K[15], r2, r7)
			K[16] = fma(K[15], r23, r17)
			K[12] = (r5 + r19)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[8] * r7)
			r7 = (K[11] * r6)
			r6 = (0.0 - r5)
			r9 = (K[15] * r6)
			r6 = (r5 * K[13])
			r10 = fma(r7, K[9], r9)
			r9 = (r5 * K[14])
			r5 = fma(r7, K[7], r6)
			r6 = fma(K[20], r8, r10)
			r10 = fma(r7, K[19], r9)
			r7 = fma(K[10], r8, r5)
			r5 = (K[17] + r6)
			r6 = fma(K[16], r8, r10)
			r8 = (K[12] + r7)
			r7 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r9 = (r5 * W[11][1])
			r11 = (r5 * W[9][1])
			r12 = (K[18] + r6)
			r6 = (r5 * W[2][1])
			r13 = fma(r8, W[0][2], r7)
			r7 = fma(r8, W[1][2], r10)
			r10 = (r5 * W[3][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r8, W[9][2], r11)
			r11 = fma(r8, W[2][2], r6)
			r6 = fma(r12, W[0][3], r13)
			r13 = fma(r12, W[1][3], r7)
			r7 = fma(r12, W[9][3], r5)
			r5 = fma(r12, W[2][3], r11)
			r11 = (r6 + W[0][4])
			r6 = fma(r8, W[3][2], r10)
			r10 = (r13 + W[1][4])
			r13 = (r7 + W[9][4])
			r7 = (r5 + W[2][4])
			r5 = (r11 * W[7][1])
			r15 = fma(r12, W[3][3], r6)
			r6 = (r11 * W[6][1])
			r11 = (r7 + 0)
			r7 = fma(r10, W[7][2], r5)
			r5 = (r15 + W[3][4])
			r15 = fma(r10, W[6][2], r6)
			r6 = fma(r8, W[11][2], r9)
			r9 = fma(r8, W[8][2], r14)
			r14 = fma(r11, W[7][3], r7)
			r7 = fma(r11, W[6][3], r15)
			r15 = fma(r12, W[11][3], r6)
			r6 = fma(r12, W[8][3], r9)
			r9 = fma(r5, W[7][4], r14)
			r14 = (1.0 / r9)
			r9 = fma(r5, W[6][4], r7)
			r5 = (r15 + W[11][4])
			r15 = (r6 + W[8][4])
			r6 = (r9 * r14)
			r9 = (r6 * r5)
			r2 = r15
			r4 = r13
			r1 = r9
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

